/*
 * wiro-ppe-qos: Lightweight Netlink controller for Qualcomm IPQ9574/IPQ5424
 * qca-nss-ppe-qdisc hardware queues (ppehtb + ppepfifo).
 *
 * Hierarchy on target physical egress device (e.g. eth1 WAN):
 *   1:0  ppehtb (root, r2q=10)
 *    └─ 1:1  ppehtb class (total link shaper = effective_mbps)
 *        ├─ 1:10 ppehtb class (priority 0 = highest HW prio, rate 30%, ceil 100%)
 *        │    └─ 10:0 ppepfifo (limit=64, set_default=0)   <-- Game / VIP queue
 *        └─ 1:20 ppehtb class (priority 1 = normal HW prio,  rate 70%, ceil 100%)
 *             └─ 20:0 ppepfifo (limit=128, set_default=1)  <-- Default / Bulk queue
 */
#include <errno.h>
#include <linux/netlink.h>
#include <linux/pkt_sched.h>
#include <linux/rtnetlink.h>
#include <net/if.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

/* QSDK 14 PPE qdisc UAPI definitions come directly from <linux/pkt_sched.h> */

struct nl_req {
	struct nlmsghdr n;
	struct tcmsg    t;
	char            buf[1024];
};

static uint32_t nl_seq = 1;

static int nl_open(void)
{
	struct sockaddr_nl sa;
	int fd = socket(AF_NETLINK, SOCK_RAW | SOCK_CLOEXEC, NETLINK_ROUTE);
	if (fd < 0)
		return -1;
	memset(&sa, 0, sizeof(sa));
	sa.nl_family = AF_NETLINK;
	if (bind(fd, (struct sockaddr *)&sa, sizeof(sa)) < 0) {
		close(fd);
		return -1;
	}
	return fd;
}

static struct rtattr *addattr_l(struct nlmsghdr *n, int maxlen, int type,
				const void *data, int alen)
{
	int len = RTA_LENGTH(alen);
	struct rtattr *rta;
	if ((int)NLMSG_ALIGN(n->nlmsg_len) + (int)RTA_ALIGN(len) > maxlen)
		return NULL;
	rta = (struct rtattr *)((char *)n + NLMSG_ALIGN(n->nlmsg_len));
	rta->rta_type = type;
	rta->rta_len = len;
	if (alen && data)
		memcpy(RTA_DATA(rta), data, alen);
	n->nlmsg_len = NLMSG_ALIGN(n->nlmsg_len) + RTA_ALIGN(len);
	return rta;
}

static struct rtattr *addattr_nest(struct nlmsghdr *n, int maxlen, int type)
{
	return addattr_l(n, maxlen, type, NULL, 0);
}

static void addattr_nest_end(struct nlmsghdr *n, struct rtattr *nest)
{
	nest->rta_len = (unsigned short)((char *)n + NLMSG_ALIGN(n->nlmsg_len) - (char *)nest);
}

static int nl_talk(int fd, struct nlmsghdr *n, int ignore_enoent)
{
	char resp[4096];
	struct nlmsghdr *h;
	ssize_t len;

	n->nlmsg_seq = nl_seq++;
	n->nlmsg_flags |= NLM_F_REQUEST | NLM_F_ACK;

	if (send(fd, n, n->nlmsg_len, 0) < 0) {
		fprintf(stderr, "netlink send failed: %s\n", strerror(errno));
		return -1;
	}

	len = recv(fd, resp, sizeof(resp), 0);
	if (len < 0) {
		fprintf(stderr, "netlink recv failed: %s\n", strerror(errno));
		return -1;
	}

	h = (struct nlmsghdr *)resp;
	if (h->nlmsg_type == NLMSG_ERROR) {
		struct nlmsgerr *err = (struct nlmsgerr *)NLMSG_DATA(h);
		if (err->error == 0)
			return 0;
		if (ignore_enoent && (-err->error == ENOENT || -err->error == EINVAL))
			return 0;
		fprintf(stderr, "netlink error: %s (%d)\n", strerror(-err->error), -err->error);
		return err->error;
	}
	return 0;
}

static int del_root_qdisc(int fd, int ifindex)
{
	struct nl_req req;
	memset(&req, 0, sizeof(req));
	req.n.nlmsg_len = NLMSG_LENGTH(sizeof(struct tcmsg));
	req.n.nlmsg_type = RTM_DELQDISC;
	req.t.tcm_family = AF_UNSPEC;
	req.t.tcm_ifindex = ifindex;
	req.t.tcm_parent = TC_H_ROOT;
	return nl_talk(fd, &req.n, 1);
}

static int add_ppehtb_root(int fd, int ifindex, uint32_t r2q)
{
	struct nl_req req;
	struct rtattr *nest;
	struct tc_ppehtb_qopt qopt;

	memset(&req, 0, sizeof(req));
	req.n.nlmsg_len = NLMSG_LENGTH(sizeof(struct tcmsg));
	req.n.nlmsg_type = RTM_NEWQDISC;
	req.n.nlmsg_flags = NLM_F_CREATE | NLM_F_EXCL;
	req.t.tcm_family = AF_UNSPEC;
	req.t.tcm_ifindex = ifindex;
	req.t.tcm_parent = TC_H_ROOT;
	req.t.tcm_handle = TC_H_MAKE(1 << 16, 0);

	addattr_l(&req.n, sizeof(req), TCA_KIND, "ppehtb", 7);
	nest = addattr_nest(&req.n, sizeof(req), TCA_OPTIONS);
	memset(&qopt, 0, sizeof(qopt));
	qopt.r2q = r2q;
	addattr_l(&req.n, sizeof(req), TCA_PPEHTB_QDISC_PARMS, &qopt, sizeof(qopt));
	addattr_nest_end(&req.n, nest);
	return nl_talk(fd, &req.n, 0);
}

static int add_ppehtb_class(int fd, int ifindex, uint32_t parent, uint32_t classid,
			    uint32_t rate_bps, uint32_t crate_bps, uint32_t prio, uint32_t overhead)
{
	struct nl_req req;
	struct rtattr *nest;
	struct tc_ppehtb_class_qopt copt;
	uint32_t burst, cburst;

	/* burst in bytes: ~4ms of rate, clamped to [16KiB, 512KiB] */
	burst = rate_bps / 250;
	if (burst < 16384) burst = 16384;
	if (burst > 524288) burst = 524288;

	cburst = crate_bps / 250;
	if (cburst < 16384) cburst = 16384;
	if (cburst > 524288) cburst = 524288;

	memset(&req, 0, sizeof(req));
	req.n.nlmsg_len = NLMSG_LENGTH(sizeof(struct tcmsg));
	req.n.nlmsg_type = RTM_NEWTCLASS;
	req.n.nlmsg_flags = NLM_F_CREATE | NLM_F_EXCL;
	req.t.tcm_family = AF_UNSPEC;
	req.t.tcm_ifindex = ifindex;
	req.t.tcm_parent = parent;
	req.t.tcm_handle = classid;

	addattr_l(&req.n, sizeof(req), TCA_KIND, "ppehtb", 7);
	nest = addattr_nest(&req.n, sizeof(req), TCA_OPTIONS);
	memset(&copt, 0, sizeof(copt));
	copt.rate = rate_bps;
	copt.burst = burst;
	copt.crate = crate_bps;
	copt.cburst = cburst;
	copt.quantum = 0; /* auto */
	copt.priority = prio;
	copt.overhead = overhead;
	addattr_l(&req.n, sizeof(req), TCA_PPEHTB_CLASS_PARMS, &copt, sizeof(copt));
	addattr_nest_end(&req.n, nest);
	return nl_talk(fd, &req.n, 0);
}

static int add_ppepfifo(int fd, int ifindex, uint32_t parent, uint32_t handle,
			uint32_t limit, uint8_t set_default)
{
	struct nl_req req;
	struct rtattr *nest;
	struct tc_ppefifo_qopt fopt;

	memset(&req, 0, sizeof(req));
	req.n.nlmsg_len = NLMSG_LENGTH(sizeof(struct tcmsg));
	req.n.nlmsg_type = RTM_NEWQDISC;
	req.n.nlmsg_flags = NLM_F_CREATE | NLM_F_EXCL;
	req.t.tcm_family = AF_UNSPEC;
	req.t.tcm_ifindex = ifindex;
	req.t.tcm_parent = parent;
	req.t.tcm_handle = handle;

	addattr_l(&req.n, sizeof(req), TCA_KIND, "ppepfifo", 9);
	nest = addattr_nest(&req.n, sizeof(req), TCA_OPTIONS);
	memset(&fopt, 0, sizeof(fopt));
	fopt.limit = limit;
	fopt.set_default = set_default;
	addattr_l(&req.n, sizeof(req), TCA_PPEFIFO_PARMS, &fopt, sizeof(fopt));
	addattr_nest_end(&req.n, nest);
	return nl_talk(fd, &req.n, 0);
}

int main(int argc, char **argv)
{
	if (argc < 3) {
		fprintf(stderr, "Usage:\n  %s apply <dev> <rate_mbps> [overhead]\n  %s clear <dev>\n",
			argv[0], argv[0]);
		return 2;
	}

	const char *cmd = argv[1];
	const char *dev = argv[2];
	unsigned int ifindex = if_nametoindex(dev);
	if (!ifindex) {
		fprintf(stderr, "interface not found: %s\n", dev);
		return 1;
	}

	int fd = nl_open();
	if (fd < 0) {
		perror("nl_open");
		return 1;
	}

	if (strcmp(cmd, "clear") == 0) {
		int r = del_root_qdisc(fd, (int)ifindex);
		close(fd);
		return r == 0 ? 0 : 1;
	}

	if (strcmp(cmd, "apply") == 0) {
		if (argc < 4) {
			fprintf(stderr, "missing rate_mbps\n");
			close(fd);
			return 2;
		}
		double mbps = atof(argv[3]);
		if (mbps < 1.0) mbps = 1.0;
		if (mbps > 2500.0) mbps = 2500.0;
		uint32_t overhead = (argc >= 5) ? (uint32_t)atoi(argv[4]) : 44;

		/* ppe_drv_qos.c: cir = (rate / 1000) * 8 kbps -> rate is in Bytes/sec */
		uint32_t total_bps = (uint32_t)(mbps * 125000.0);
		uint32_t game_rate = (uint32_t)(total_bps * 0.30);
		uint32_t norm_rate = (uint32_t)(total_bps * 0.70);
		if (game_rate < 125000) game_rate = 125000;
		if (norm_rate < 125000) norm_rate = 125000;

		del_root_qdisc(fd, (int)ifindex);

		if (add_ppehtb_root(fd, (int)ifindex, 10) != 0) goto fail;
		/* 1:1 root shaper class */
		if (add_ppehtb_class(fd, (int)ifindex, TC_H_MAKE(1 << 16, 0),
				     TC_H_MAKE(1 << 16, 1),
				     total_bps, total_bps, 0, overhead) != 0) goto fail;
		/* 1:10 Game / VIP strict priority 0 */
		if (add_ppehtb_class(fd, (int)ifindex, TC_H_MAKE(1 << 16, 1),
				     TC_H_MAKE(1 << 16, 0x10),
				     game_rate, total_bps, 0, overhead) != 0) goto fail;
		if (add_ppepfifo(fd, (int)ifindex, TC_H_MAKE(1 << 16, 0x10),
				 TC_H_MAKE(0x10 << 16, 0), 128, 0) != 0) goto fail;
		/* 1:20 Default / Bulk priority 1 (strictly lower than 1:10) */
		if (add_ppehtb_class(fd, (int)ifindex, TC_H_MAKE(1 << 16, 1),
				     TC_H_MAKE(1 << 16, 0x20),
				     norm_rate, total_bps, 1, overhead) != 0) goto fail;
		if (add_ppepfifo(fd, (int)ifindex, TC_H_MAKE(1 << 16, 0x20),
				 TC_H_MAKE(0x20 << 16, 0), 512, 1) != 0) goto fail;

		close(fd);
		printf("OK dev=%s rate=%.1fMbps (%u B/s) prio0=1:10 default=1:20\n",
		       dev, mbps, total_bps);
		return 0;

fail:
		del_root_qdisc(fd, (int)ifindex);
		close(fd);
		return 1;
	}

	fprintf(stderr, "unknown command: %s\n", cmd);
	close(fd);
	return 2;
}
