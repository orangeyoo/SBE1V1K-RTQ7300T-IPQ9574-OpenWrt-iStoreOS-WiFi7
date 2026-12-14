#
# Copyright (c) 2020, The Linux Foundation. All rights reserved.
#
# Copyright (c) 2023, Qualcomm Innovation Center, Inc. All rights reserved.
#
# Permission to use, copy, modify, and/or distribute this software for any
# purpose with or without fee is hereby granted, provided that the above
# copyright notice and this permission notice appear in all copies.
#
# THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
# WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
# MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
# ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
# WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
# ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
# OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
#

. /lib/functions.sh
. /lib/upgrade/common.sh
. /usr/share/libubox/jshn.sh

RAMFS_COPY_DATA="/etc/fw_env.config /var/lock/fw_printenv.lock /etc/board.json /usr/share/libubox/jshn.sh"
RAMFS_COPY_BIN="/usr/bin/dumpimage /usr/sbin/ubiattach /usr/sbin/ubidetach
	/usr/sbin/ubiformat /usr/sbin/ubiupdatevol /bin/rm /usr/bin/find
	/usr/sbin/mkfs.ext4 /usr/sbin/fw_printenv /sbin/lsmod /usr/bin/jshn"

# Orangeyoo SBE1V1K: two upgrade formats are accepted, matching what the
# webfix recovery page takes:
#   raw  - kernel32 image: FIT kernel padded to 32 MiB, squashfs at 32 MiB
#   tar  - OpenWrt sysupgrade tar: CONTROL (BOARD=askey_sbe1v1k), kernel, root
# Single eMMC bank: kernel -> partition "kernel" (P26), rootfs -> "rootfs" (P27).
sbe1v1k_check_uboot() {
	local uver
	[ -r /proc/device-tree/chosen/u-boot,version ] || {
		echo "Error: missing U-Boot identity; this firmware requires Wiro-Orangeyoo-webfix U-Boot. Abort..."
		return 1
	}
	uver=$(tr -d '\0' < /proc/device-tree/chosen/u-boot,version 2>/dev/null)
	case "$uver" in
		*Wiro-Orangeyoo-webfix*)
			return 0
			;;
		*)
			echo "Error: incompatible U-Boot ($uver); please flash matching Wiro U-Boot first. Abort..."
			return 1
			;;
	esac
}

sbe1v1k_image_format() {
	if [ "$(dd if="$1" bs=1 count=12 2>/dev/null)" = "WIRO-SBE1V1K" ] && \
	   [ "$(dd if="$1" bs=512 skip=65537 count=1 2>/dev/null | hexdump -v -n 4 -e '1/1 "%.2x"')" = "68737173" ]; then
		echo wiro
	elif [ "$(dd if="$1" bs=1 skip=257 count=5 2>/dev/null)" = "ustar" ]; then
		echo tar
	elif [ "$(dd if="$1" bs=512 skip=65536 count=1 2>/dev/null | hexdump -v -n 4 -e '1/1 "%.2x"')" = "68737173" ]; then
		echo raw
	fi
}

# Size in bytes of an eMMC partition given its device node; $2 when the node
# or its sysfs entry cannot be read.
sbe1v1k_part_bytes() {
	local n s
	n=$(basename "$(readlink -f "$1" 2>/dev/null)" 2>/dev/null)
	if [ -n "$n" ] && { read -r s < "/sys/class/block/$n/size"; } 2>/dev/null && [ "$s" -gt 0 ] 2>/dev/null; then
		echo $(( s * 512 ))
	else
		echo "$2"
	fi
}

# The image has to fit what is written: the first 32 MiB of a kernel32 image
# go to the kernel partition (P26), everything after it to the rootfs
# partition (P27); a tar carries the two parts as members. do_stage2 does
# not look at the write result and reboots regardless, so an oversized
# image left a truncated rootfs and an unbootable unit (recovery page
# needed). Up to 1.1.3 no size was checked at all (node check 2026-11-29:
# a 1100 MiB kernel32 image and a tar with a 40 MiB kernel member passed).
sbe1v1k_check_image() {
	local img="$1" size kbytes rbytes ksize rsize
	sbe1v1k_check_uboot || return 1
	case "$(sbe1v1k_image_format "$img")" in
	wiro)
		[ "$(dd if="$img" bs=512 skip=1 count=1 2>/dev/null | hexdump -v -n 4 -e '1/1 "%.2x"')" = "d00dfeed" ] || {
			echo "Error: no FIT kernel after WIRO header in "$img". Abort..."; return 1; }
		rbytes=$(sbe1v1k_part_bytes "$(find_mmc_part rootfs)" $((1024 * 1048576)))
		size=$(wc -c < "$img")
		{ [ "$size" -gt $((32 * 1048576 + 512)) ] && [ "$size" -le $((32 * 1048576 + 512 + rbytes)) ]; } || {
			echo "Error: "$img" is $size bytes; WIRO kernel32 layout holds 512 + 32 MiB + $rbytes bytes. Abort..."; return 1; }
		;;
	raw)
		[ "$(dd if="$img" bs=4 count=1 2>/dev/null | hexdump -v -n 4 -e '1/1 "%.2x"')" = "d00dfeed" ] || {
			echo "Error: no FIT kernel at offset 0 of \"$img\". Abort..."; return 1; }
		rbytes=$(sbe1v1k_part_bytes "$(find_mmc_part rootfs)" $((1024 * 1048576)))
		size=$(wc -c < "$img")
		{ [ "$size" -gt $((32 * 1048576)) ] && [ "$size" -le $((32 * 1048576 + rbytes)) ]; } || {
			echo "Error: \"$img\" is $size bytes; the kernel32 layout holds 32 MiB + $rbytes bytes (rootfs partition). Abort..."; return 1; }
		;;
	tar)
		local board_dir=$(tar tf "$img" | grep -m 1 '^sysupgrade-.*/$')
		[ "$board_dir" = "sysupgrade-askey_sbe1v1k/" ] || {
			echo "Error: \"$img\" is not an askey_sbe1v1k sysupgrade tar. Abort..."; return 1; }
		[ "$(tar xOf "$img" sysupgrade-askey_sbe1v1k/CONTROL 2>/dev/null)" = "BOARD=askey_sbe1v1k" ] || {
			echo "Error: CONTROL board mismatch in \"$img\". Abort..."; return 1; }
		[ "$(tar xOf "$img" sysupgrade-askey_sbe1v1k/kernel 2>/dev/null | dd bs=4 count=1 2>/dev/null | hexdump -v -n 4 -e '1/1 "%.2x"')" = "d00dfeed" ] || {
			echo "Error: tar kernel member is not a FIT. Abort..."; return 1; }
		[ "$(tar xOf "$img" sysupgrade-askey_sbe1v1k/root 2>/dev/null | dd bs=4 count=1 2>/dev/null)" = "hsqs" ] || {
			echo "Error: tar root member is not squashfs. Abort..."; return 1; }
		kbytes=$(sbe1v1k_part_bytes "$(find_mmc_part kernel)" $((32 * 1048576)))
		rbytes=$(sbe1v1k_part_bytes "$(find_mmc_part rootfs)" $((1024 * 1048576)))
		# busybox tar -tv: "-rw-r--r-- root/root <size> <date> <time> <name>"
		ksize=$(tar tvf "$img" 2>/dev/null | awk '$NF == "sysupgrade-askey_sbe1v1k/kernel" {print $3; exit}')
		rsize=$(tar tvf "$img" 2>/dev/null | awk '$NF == "sysupgrade-askey_sbe1v1k/root" {print $3; exit}')
		case "$ksize$rsize" in
			*[!0-9]*|'')
				echo "Error: cannot read the member sizes of \"$img\". Abort..."; return 1 ;;
		esac
		[ "$ksize" -le "$kbytes" ] || {
			echo "Error: tar kernel member is $ksize bytes, the kernel partition holds $kbytes. Abort..."; return 1; }
		[ "$rsize" -le "$rbytes" ] || {
			echo "Error: tar root member is $rsize bytes, the rootfs partition holds $rbytes. Abort..."; return 1; }
		;;
	*)
		echo "Error: \"$1\" is neither a kernel32 image nor an askey_sbe1v1k sysupgrade tar. Abort..."
		return 1
		;;
	esac
	echo 1711 > /proc/sys/vm/min_free_kbytes
	echo 3 > /proc/sys/vm/drop_caches
	return 0
}

sbe1v1k_do_upgrade() {
	local img="$1"
	local kerneldev="$(find_mmc_part kernel)"
	local rootdev="$(find_mmc_part rootfs)"
	[ -b "$kerneldev" ] || kerneldev=/dev/mmcblk0p26
	[ -b "$rootdev" ] || rootdev=/dev/mmcblk0p27
	if [ ! -b "$kerneldev" ] || [ ! -b "$rootdev" ]; then
		echo "Error: kernel/rootfs partitions not found. Abort..."
		return 1
	fi
	case "$(sbe1v1k_image_format "$img")" in
	wiro)
		dd if="$img" bs=512 skip=1 count=65536 2>/dev/null | dd of="$kerneldev" bs=1M conv=fsync 2>/dev/null &&
		dd if="$img" bs=512 skip=65537 2>/dev/null | dd of="$rootdev" bs=1M conv=fsync 2>/dev/null
		;;
	raw)
		dd if="$img" bs=1M count=32 of="$kerneldev" conv=fsync 2>/dev/null &&
		dd if="$img" bs=1M skip=32 of="$rootdev" conv=fsync 2>/dev/null
		;;
	tar)
		tar xOf "$img" sysupgrade-askey_sbe1v1k/kernel | dd of="$kerneldev" bs=1M conv=fsync 2>/dev/null &&
		tar xOf "$img" sysupgrade-askey_sbe1v1k/root | dd of="$rootdev" bs=1M conv=fsync 2>/dev/null
		;;
	*)
		false
		;;
	esac || {
		echo "Error: writing kernel/rootfs failed. Abort..."
		return 1
	}
	sync
	return 0
}

# `sysupgrade -n` (LuCI: "keep settings" unchecked) promises a configuration
# reset. The overlay partition (rootfs_data, P28) is not part of the image,
# so up to 1.1.3 such an upgrade kept every setting, the root password
# included. Drop the overlayfs layers instead: fstools creates upper/ and
# work/ again on the next boot and uci-defaults run on the empty overlay.
# Everything else at the partition root stays (.fs_state and any file a unit
# keeps there).
sbe1v1k_reset_overlay() {
	local ovl="$(find_mmc_part rootfs_data)"
	[ -b "$ovl" ] || ovl=/dev/mmcblk0p28
	if [ ! -b "$ovl" ]; then
		echo "Warning: overlay partition not found; configuration kept."
		return 0
	fi
	mkdir -p /tmp/overlay
	if ! mount -t ext4 "$ovl" /tmp/overlay; then
		echo "Warning: cannot mount $ovl; configuration kept."
		return 0
	fi
	rm -rf /tmp/overlay/upper /tmp/overlay/work
	rm -f /tmp/overlay/sysupgrade.tgz
	sync
	umount /tmp/overlay
	echo "Configuration reset (sysupgrade -n)."
}

get_board_details() {
	local JSON_FILE="/etc/board.json"
	local info_value

	json_load_file "$JSON_FILE"

	case $1 in
		"model_name")
			json_select model
			json_get_var info_value name
			info_value=${info_value##*/}
			;;
		*)
			json_get_var info_value $1
			;;
	esac

	echo $info_value
}

get_full_section_name() {
	local img=$1
	local sec=$2

	dumpimage -l ${img} | grep "^ Image.*(${sec})" | \
		sed 's,^ Image.*(\(.*\)),\1,'
}

image_contains() {
	local img=$1
	local sec=$2
	dumpimage -l ${img} | grep -q "^ Image.*(${sec}.*)" || return 1
}

print_sections() {
	local img=$1

	dumpimage -l ${img} | awk '/^ Image.*(.*)/ { print gensub(/Image .* \((.*)\)/,"\\1", $0) }'
}

image_has_mandatory_section() {
	local img=$1
	local mandatory_sections=$2

	for sec in ${mandatory_sections}; do
		image_contains $img ${sec} || {\
			return 1
		}
	done
}

image_demux() {
	local img=$1

	for sec in $(print_sections ${img}); do
		local fullname=$(get_full_section_name ${img} ${sec})

		local position=$(dumpimage -l ${img} | grep "(${fullname})" | awk '{print $2}')
		version=$(dumpimage -V 2>&1 | awk '{split($3, a, "."); print a[1]}')

		if [ "$version" == "2016" ]; then
			dumpimage -i ${img} -o /tmp/${fullname}.bin -T "flat_dt" -p "${position}" ${fullname} > /dev/null || { \
				echo "Error while extracting \"${sec}\" from ${img}"
				return 1
			}
		else
			dumpimage -o /tmp/${fullname}.bin -T "flat_dt" -p "${position}" ${img} > /dev/null || { \
				echo "Error while extracting \"${sec}\" from ${img}"
				return 1
			}
		fi
	done
	return 0
}

image_is_FIT() {
	if ! dumpimage -l $1 > /dev/null 2>&1; then
		echo "$1 is not a valid FIT image"
		return 1
	fi
	return 0
}

do_flash_mtd() {
	local bin=$1
	local mtdname=$2
	local append=""
	local mtdname_rootfs="rootfs"
	local boot_layout=`find / -name boot_layout`
	local flash_type=`fw_printenv | grep flash_type=11`

	local mtdpart=$(grep "\"${mtdname}\"" /proc/mtd | awk -F: '{print $1}')
	if [ ! -n "$mtdpart" ]; then
		echo "$mtdname is not available" && return
	fi

	local pgsz=$(cat /sys/class/mtd/${mtdpart}/writesize)

	local mtdpart_rootfs=$(grep "\"${mtdname_rootfs}\"" /proc/mtd | awk -F: '{print $1}')

	# This switch is required only for QSPI NAND boot with 4K page size
	# since PBL doesn't have 4K page support.
	if [ $mtdname == "0:SBL1" -a -n $boot_layout -a -n $flash_type ]; then
		mtd erase "/dev/${mtdpart}"
		ubidetach -f -p /dev/${mtdpart_rootfs}
		# Switch to 2K layout for flashing (writing) SBL partition
		echo 1 > $boot_layout
		dd if=/tmp/${bin}.bin bs=${pgsz} conv=sync | mtd write - "/dev/${mtdpart}"
		# Switch back to 4K layout for flashing (writing) all other partitions
		echo 0 > $boot_layout
	else
		[ -f "$UPGRADE_BACKUP" -a "$2" == "rootfs" ] && append="-j $UPGRADE_BACKUP"
		dd if=/tmp/${bin}.bin bs=${pgsz} conv=sync | mtd $append -e "/dev/${mtdpart}" write - "/dev/${mtdpart}"
	fi
}

do_flash_emmc() {
	local bin=$1
	local emmcblock=$2

	dd if=/dev/zero of=${emmcblock} &> /dev/null
	dd if=/tmp/${bin}.bin of=${emmcblock}
}

do_flash_partition() {
	local bin=$1
	local mtdname=$2
	local emmcblock="$(find_mmc_part "$mtdname")"

	if [ -e "$emmcblock" ]; then
		do_flash_emmc $bin $emmcblock
	else
		do_flash_mtd $bin $mtdname
	fi
}

get_alternate_bootconfig() {
	local age0=$(cat /proc/boot_info/bootconfig0/age)
        local age1=$(cat /proc/boot_info/bootconfig1/age)

	if [ -e /proc/upgrade_info/trybit ]; then
		if [ $age0 -le $age1 ]; then
			echo "bootconfig0"
		else
			echo "bootconfig1"
		fi
	else
		echo "bootconfig0 bootconfig1"
	fi
}

get_current_bootconfig() {
	local bcname=$1
	local age0=$(cat /proc/boot_info/bootconfig0/age)
	local age1=$(cat /proc/boot_info/bootconfig1/age)

	if [ -e /proc/upgrade_info/trybit ]; then
		if [ $age0 -le $age1 ]; then
			echo "bootconfig1"
		else
			echo "bootconfig0"
		fi
	else
		echo $bcname
	fi
}

do_flash_bootconfig() {
	local bin=$1
	local mtdname=$2

	# Fail safe upgrade
	if [ -f /proc/boot_info/$bin/getbinary_bootconfig ]; then
		cat /proc/boot_info/$bin/getbinary_bootconfig > /tmp/${bin}.bin
		do_flash_partition $bin $mtdname
	fi
}

do_flash_failsafe_partition() {
	local bin=$1
	local mtdname=$2
	local emmcblock
	local primaryboot
	local default_mtd
	local primary_bcname

	#Failsafe upgrade
	default_mtd=$mtdname
	for bcname in $(get_alternate_bootconfig)
	do
		[ -f /proc/boot_info/$bcname/$default_mtd/upgradepartition ] && {
			primary_bcname=$(get_current_bootconfig $bcname)
			primaryboot=$(cat /proc/boot_info/$primary_bcname/$default_mtd/primaryboot)
			mtdname=$(cat /proc/boot_info/$primary_bcname/$default_mtd/upgradepartition)
			echo $((primaryboot ^= 1)) > /proc/boot_info/$bcname/$default_mtd/primaryboot
		}
	done
	emmcblock="$(find_mmc_part "$mtdname")"

	if [ -e "$emmcblock" ]; then
		do_flash_emmc $bin $emmcblock
	else
		do_flash_mtd $bin $mtdname
	fi

}

do_flash_ubi() {
	local bin=$1
	local mtdname=$2
	local alive=$(cat /tmp/.alive_upgrade)
	local mtdpart
	local primaryboot
	local default_mtd
	local primary_bcname

	mtdpart=$(grep "\"${mtdname}\"" /proc/mtd | awk -F: '{print $1}')

	if [ $alive -eq 0 ]; then
		ubidetach -f -p /dev/${mtdpart}
	fi

	# Fail safe upgrade
	default_mtd=$mtdname
	for bcname in $(get_alternate_bootconfig)
	do
		[ -f /proc/boot_info/$bcname/$default_mtd/upgradepartition ] && {
			primary_bcname=$(get_current_bootconfig $bcname)
			primaryboot=$(cat /proc/boot_info/$primary_bcname/$default_mtd/primaryboot)
			mtdname=$(cat /proc/boot_info/$bcname/$default_mtd/upgradepartition)
			echo $((primaryboot ^= 1)) > /proc/boot_info/$bcname/$default_mtd/primaryboot
		}
	done

	mtdpart=$(grep "\"${mtdname}\"" /proc/mtd | awk -F: '{print $1}')
	ubiformat /dev/${mtdpart} -y -f /tmp/${bin}.bin
}

do_flash_failsafe_ubi_volume() {
	local bin=$1
	local mtdname=$2
	local vol_name=$3
	local tmpfile="${bin}.bin"
	local mtdpart
	local default_mtd

	default_mtd=$mtdname
	for bcname in $(get_alternate_bootconfig)
	do
		[ -f /proc/boot_info/$bcname/$default_mtd/upgradepartition ] && {
			mtdname=$(cat /proc/boot_info/$bcname/$default_mtd/upgradepartition)
		}
	done

	mtdpart=$(grep "\"${mtdname}\"" /proc/mtd | awk -F: '{print $1}')

	if [ ! -n "$mtdpart" ]; then
		echo "$mtdname is not available" && return
	fi

	ubiattach -p /dev/${mtdpart}

	volumes=$(ls /sys/class/ubi/*/ | grep ubi._.*)

	for vol in ${volumes}
	do
		[ -f /sys/class/ubi/${vol}/name ] && name=$(cat /sys/class/ubi/${vol}/name)
			[ ${name} == ${vol_name} ] && m_vol=${vol}
	done

	ubiupdatevol /dev/${m_vol} /tmp/${tmpfile}
}

do_flash_tz() {
	local sec=$1
	local mtdpart=$(grep "\"0:QSEE\"" /proc/mtd | awk -F: '{print $1}')
	local emmcblock="$(find_mmc_part "0:QSEE")"

	if [ -n "$mtdpart" -o -e "$emmcblock" ]; then
		do_flash_failsafe_partition ${sec} "0:QSEE"
	fi
}

do_flash_ddr() {
	local sec=$1
	local mtdpart=$(grep "\"0:CDT\"" /proc/mtd | awk -F: '{print $1}')
	local emmcblock="$(find_mmc_part "0:CDT")"

	if [ -n "$mtdpart" -o -e "$emmcblock" ]; then
		do_flash_failsafe_partition ${sec} "0:CDT"
	fi
}

to_lower ()
{
	echo $1 | awk '{print tolower($0)}'
}

to_upper ()
{
	echo $1 | awk '{print toupper($0)}'
}

image_is_nand()
{
	local nand_part="$(find_mtd_part "ubi_rootfs")"
	[ -e "$nand_part" ] || return 1

}

get_fw_name() {
	local wifi_ipq=$(get_board_details "wififw_name")
	wifi_ipq=${wifi_ipq%_squashfs*}

	echo $wifi_ipq
}

flash_section() {
	local sec=$1
	local board=$(get_board_details "board_name")
	local board_model=$(to_lower $(get_board_details "model_name"))

	case "${sec}" in
		hlos*) image_is_nand && return || do_flash_failsafe_partition ${sec} "0:HLOS";;
		rootfs*) image_is_nand && return || do_flash_failsafe_partition ${sec} "rootfs";;
		wifi_fw_$(get_fw_name)-*) do_flash_failsafe_partition ${sec} "0:WIFIFW"; do_flash_failsafe_ubi_volume ${sec} "rootfs" "wifi_fw" ;;
		ubi*) image_is_nand || return && do_flash_ubi ${sec} "rootfs";;
		sbl1*) do_flash_partition ${sec} "0:SBL1"; \
			do_flash_partition ${sec} "0:SBL1_1";;
		u-boot*) do_flash_failsafe_partition ${sec} "0:APPSBL";;
		ddr-$(to_upper $board_model)_*) do_flash_ddr ${sec};;
		ddr-${board_model}-*) do_flash_failsafe_partition ${sec} "0:DDRCONFIG";;
		tz*) do_flash_tz ${sec};;
		tme*) do_flash_failsafe_partition ${sec} "0:TME";;
		devcfg*) do_flash_failsafe_partition ${sec} "0:DEVCFG";;
		apdp*) do_flash_failsafe_partition ${sec} "0:APDP";;
		rpm*) do_flash_failsafe_partition ${sec} "0:RPM";;
		*) echo "Section ${sec} ignored"; return 1;;
	esac

	echo "Flashed ${sec}"
}

erase_emmc_config() {
	local mtdpart=$(cat /proc/mtd | grep rootfs)
	local emmcblock="$(find_mmc_part "rootfs_data")"
	if [ -z "$mtdpart" -a -e "$emmcblock" ]; then
		yes | mkfs.ext4 "$emmcblock"
	fi
}

platform_check_image() {
	local board=$(get_board_details "board_name")
	local board_model=$(to_lower $(get_board_details "model_name"))
	if [ "$board" = "askey,sbe1v1k" ]; then
		sbe1v1k_check_image "$1"
		return $?
	fi

	local mandatory_nand="ubi"
	local mandatory_nor_emmc="hlos fs"
	local mandatory_nor="hlos"
	local mandatory_section_found=0
	local ddr_section="ddr"
	local optional="sb11 sbl2 u-boot lkboot ddr-${board_model} tz rpm"
	local ignored="mibib bootconfig"

	image_is_FIT $1 || return 1

	image_has_mandatory_section $1 ${mandatory_nand} && {\
		mandatory_section_found=1
	}

	image_has_mandatory_section $1 ${mandatory_nor_emmc} && {\
		mandatory_section_found=1
	}

	image_has_mandatory_section $1 ${mandatory_nor} && {\
		mandatory_section_found=1
	}

	if [ $mandatory_section_found -eq 0 ]; then
		echo "Error: mandatory section(s) missing from \"$1\". Abort..."
		return 1
	fi

	image_has_mandatory_section $1 $ddr_section && {\
		image_contains $1 ddr-$board_model || {\
			image_contains $1 ddr-$(to_upper $board_model) || {\
			return 1
			}
		}
	}
	for sec in ${optional}; do
		image_contains $1 ${sec} || {\
			echo "Warning: optional section \"${sec}\" missing from \"$1\". Continue..."
		}
	done

	for sec in ${ignored}; do
		image_contains $1 ${sec} && {\
			echo "Warning: section \"${sec}\" will be ignored from \"$1\". Continue..."
		}
	done

	echo 1711 > /proc/sys/vm/min_free_kbytes
	echo 3 > /proc/sys/vm/drop_caches

	image_demux $1 || {\
		echo "Error: \"$1\" couldn't be extracted. Abort..."
		return 1
	}

	[ -f /tmp/hlos_version ] && rm -f /tmp/*_version
	dumpimage -c $1
	if [[ "$?" == 0 ]];then
		return $?
	else
		echo "Rebooting the system"
		reboot
		return 1
	fi
}

do_upgrade() {
	v "Performing system upgrade..."
	if [ ! -e /proc/boot_info/bootconfig0/ ] && [ ! -e /proc/boot_info/bootconfig1/ ]; then
		echo " Bootconfig is not available. Aborting upgrade..... "
		exit 1
	fi

	if type 'platform_do_upgrade' >/dev/null 2>/dev/null; then
		platform_do_upgrade "$ARGV"
	else
		default_do_upgrade "$ARGV"
	fi

	if [ "$SAVE_CONFIG" -eq 1 ] && type 'platform_copy_config' >/dev/null 2>/dev/null; then
		platform_copy_config
	fi

	v "Upgrade completed"
}

platform_do_upgrade() {
	local board_check=$(get_board_details "board_name")
	if [ "$board_check" = "askey,sbe1v1k" ]; then
		# stage2 passes the image via $IMAGE and may relocate it under /tmp/root
		local img="$IMAGE"
		[ -f "$img" ] || img="$1"
		[ -f "$img" ] || img="/tmp/root/sysup.bin"
		[ -f "$img" ] || img="/tmp/sysup.bin"
		if [ ! -f "$img" ]; then
			echo "Error: upgrade image not found for stage2 write. Abort..."
			return 1
		fi
		sbe1v1k_do_upgrade "$img" || return 1
		# stage2 passes an empty UPGRADE_BACKUP for `sysupgrade -n`. The
		# running system has /rom, the stage2 ramfs has not: nothing is ever
		# reset outside an actual upgrade.
		if [ -z "${UPGRADE_BACKUP:-}" ] && [ ! -d /rom ]; then
			sbe1v1k_reset_overlay
		fi
		return 0
	fi
	local upgrade_set=$(get_board_details "sysupgrade")
	local alive=$(cat /tmp/.alive_upgrade)

	# verify some things exist before erasing
	if [ ! -e $1 ]; then
		echo "Error: Can't find $1 after switching to ramfs, aborting upgrade!"
		reboot
	fi

	for sec in $(print_sections $1); do
		if [ ! -e /tmp/${sec}.bin ]; then
			echo "Error: Cant' find ${sec} after switching to ramfs, aborting upgrade!"
			reboot
		fi
	done

	case "$upgrade_set" in
	true)
		for sec in $(print_sections $1); do
			flash_section ${sec}
		done

		# update bootconfig to register that fw upgrade has been done
		for bcname in $(get_alternate_bootconfig)
		do
			if [ $bcname = "bootconfig0" ]; then
				do_flash_bootconfig $bcname "0:BOOTCONFIG"
			else
				do_flash_bootconfig $bcname "0:BOOTCONFIG1"
			fi
		done

		#setting Try bit for upgrade without config preserve
		if [ $alive -eq 0 ]; then
			if [ -e /proc/upgrade_info/trybit ]; then
				echo 1 > /proc/upgrade_info/trybit
			fi
		fi

		erase_emmc_config
		return 0;
		;;
	esac

	echo "Upgrade failed!"
	return 1;
}

age_do_upgrade(){
	age0=$(cat /proc/boot_info/bootconfig0/age)
	age1=$(cat /proc/boot_info/bootconfig1/age)

	if [ -e /proc/upgrade_info/trybit ]; then
		if [ $age0 -eq $age1 ]; then
			ageinc=$((age0+1))
			echo $ageinc > /proc/boot_info/bootconfig0/age
			do_flash_bootconfig bootconfig0 "0:BOOTCONFIG"
		elif [ $age0 -lt $age1 ]; then
			ageinc=$((age0+2))
			echo $ageinc > /proc/boot_info/bootconfig0/age
			do_flash_bootconfig bootconfig0 "0:BOOTCONFIG"
		else
			ageinc=$((age1+2))
			echo $ageinc > /proc/boot_info/bootconfig1/age
			do_flash_bootconfig bootconfig1 "0:BOOTCONFIG1"
		fi
	else
		echo "Not in Try mode"
	fi
}

# activate_bootconfig() - activates bootconfig0 or bootconfig1 for OMCI upgrade
# It sets trybit only if the upgraded bootconfig is having lower age
activate_bootconfig() {
	age0=$(cat /proc/boot_info/bootconfig0/age)
	age1=$(cat /proc/boot_info/bootconfig1/age)

	if [ "$1" -eq "0" ]; then
		if [ $age0 -le $age1 ]; then
			echo 1 > /proc/upgrade_info/trybit
		fi
	else
		if [ $age1 -le $age0 ]; then
			echo 1 > /proc/upgrade_info/trybit
		fi
	fi
}

# commit_bootconfig() - commits bootconfig0 or bootconfig1 for OMCI upgrade
# It increaments age of the currently booted bootconfig and updates into
# flash after age increament.
commit_bootconfig() {
	age0=$(cat /proc/boot_info/bootconfig0/age)
	age1=$(cat /proc/boot_info/bootconfig1/age)

	if [ "$1" -eq "0" ]; then
		if [ $age0 -le $age1 ]; then
			age1=$((age1+1))
			echo $age1 > /proc/boot_info/bootconfig0/age
			do_flash_bootconfig bootconfig0 "0:BOOTCONFIG"
		fi
	else
		if [ $age1 -le $age0 ]; then
			age0=$((age0+1))
			echo $age0 > /proc/boot_info/bootconfig1/age
			do_flash_bootconfig bootconfig1 "0:BOOTCONFIG1"
		fi
	fi
}

get_magic_long_at() {
        dd if="$1" skip=$(( 65536 / 4 * $2 )) bs=4 count=1 2>/dev/null | hexdump -v -e '1/1 "%.2x"'
}

# find rootfs_data start magic
platform_get_offset() {
        offsetcount=0
        magiclong="x"

        while magiclong=$( get_magic_long_at "$1" "$offsetcount" ) && [ -n "$magiclong" ]; do
                case "$magiclong" in
                        "deadc0de"|"19852003")
                                echo $(( $offsetcount * 65536 ))
                                return
                        ;;
                esac
                offsetcount=$(( $offsetcount + 1 ))
        done
	echo $(( $offsetcount * 65536 ))
}

platform_copy_config() {
	local board_check=$(get_board_details "board_name")
	if [ "$board_check" = "askey,sbe1v1k" ]; then
		# The overlay partition (rootfs_data, P28) is not touched by the
		# upgrade, so the configuration survives as it is. The archive is
		# staged at its root anyway: fstools moves it into the upper layer
		# (libfstools/mount.c), preinit extracts it (80_mount_root) and
		# /etc/init.d/done removes it - that is what restores the extra
		# files of `sysupgrade -f`. stage2 has already unmounted /overlay,
		# so the partition can be mounted here.
		# Up to 1.1.3 the device came from `mount | awk '$2=="/overlay"'`,
		# which never matched (busybox mount prints "<dev> on <mountpoint>",
		# so $2 is "on", and /overlay was unmounted by then anyway): every
		# config-keeping upgrade printed "config not preserved".
		local ovl="$(find_mmc_part rootfs_data)"
		[ -b "$ovl" ] || ovl=/dev/mmcblk0p28
		mkdir -p /tmp/overlay
		if [ ! -b "$ovl" ] || ! mount -t ext4 "$ovl" /tmp/overlay; then
			echo "Warning: cannot stage the config archive on $ovl; the overlay keeps the current configuration."
			return 0
		fi
		cp /tmp/sysupgrade.tgz /tmp/overlay/ || echo "Warning: copying the config archive to the overlay failed"
		sync
		umount /tmp/overlay
		return 0
	fi
	local nand_part="$(find_mtd_part "ubi_rootfs")"
	local emmcblock="$(find_mmc_part "rootfs")"
	local alive=$(cat /tmp/.alive_upgrade)
	local upgradepart
	mkdir -p /tmp/overlay

	#setting Try bit
	if [ $alive -eq 0 ]; then
		if [ -e /proc/upgrade_info/trybit ]; then
			echo 1 > /proc/upgrade_info/trybit
		fi
	fi

	for bcname in $(get_alternate_bootconfig)
	do
		[ -f /proc/boot_info/$bcname/rootfs/upgradepartition ] && {
			upgradepart=$(cat /proc/boot_info/$bcname/rootfs/upgradepartition)
		}
	done

	if [ -e "${nand_part%% *}" ]; then
		local mtdpart
		mtdpart=$(grep "\"${upgradepart}\"" /proc/mtd | awk -F: '{print $1}')
		ubiattach -p /dev/${mtdpart}
		mount -t ubifs ubi0:rootfs_data /tmp/overlay
	elif [ -e "$emmcblock" ]; then
		losetup --detach-all
		local data_blockoffset="$(platform_get_offset $(ls /tmp/rootfs-*))"
		local loopdev="$(losetup -f)"
		[ "$upgradepart" == "rootfs" ] && upgradepart="rootfs_1" || upgradepart="rootfs"
		emmcblock="$(find_mmc_part ${upgradepart})"
		losetup -o $data_blockoffset $loopdev $emmcblock || {
			echo "Failed to mount looped rootfs_data."
			reboot
		}
		echo y | mkfs.ext4 -F -L rootfs_data $loopdev
		mount -t ext4 "$loopdev" /tmp/overlay
	fi

	cp /tmp/sysupgrade.tgz /tmp/overlay/
	sync
	umount /tmp/overlay
}

