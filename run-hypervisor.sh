#!/bin/sh
HOSTADDR=$1
GUESTADDR=$2
TMPIMG=$(mktemp)

CLOUDINIT=$(./create-cloud-init.sh ${USER} ${HOSTADDR} ${GUESTADDR})

qemu-img convert -f raw -O qcow2 debian-12-genericcloud-amd64.raw "${TMPIMG}"

timeout --foreground -k 900 -s 9 300 cloud-hypervisor \
	--firmware ./hypervisor-fw \
	--disk path=${TMPIMG} path=cloudinit.img \
	--cpus boot=1 --memory size=512M \
	--net "tap=,mac=,ip=${HOSTADDR},mask=255.255.255.252" --serial tty --console off
rm -- "${TMPIMG}"

# remove cloudinit
DIRRM=$(dirname $CLOUDINIT)
if [ $(dirname $DIRRM) == "/tmp" ]; then
        echo "dryrun: rm $CLOUDINIT"
fi
