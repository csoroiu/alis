#!/bin/bash -e
readonly PROGNAME=$(basename "$0")
readonly PROGDIR="$(dirname -- "$(readlink -f -- "$0")")"
readonly ARGS=("$@")

if [[ $# -ne 2 ]]; then
    echo "Invalid arguments provided."
    echo "First argument needs to be the device where to write the image"
    echo "Second argument needs to be the distro name:"
    echo " raspios_full_armhf, raspios_armhf, raspios_lite_armhf,"
    echo " raspios_full_arm64, raspios_arm64, raspios_lite_arm64"
    exit 1
fi

if [[ "$EUID" -eq 0 ]]; then
  echo "Do not run this script as root."
  exit
fi

device="$1"
distro="$2"

#downloading file
"${PROGDIR}/rpi-raspios-get.sh" "${distro}"

#real file_name is known only after download
file_name=$(readlink -- "${distro}.img.xz")

#writing image to disk
sudo --preserve-env=ALIS_DEPLOY_HOSTNAME "${PROGDIR}/write-image.sh" "${device}" "${file_name}"

#patching distro
sudo --preserve-env=ALIS_DEPLOY_HOSTNAME "${PROGDIR}/rpi-raspios-patch.sh" "${device}"
