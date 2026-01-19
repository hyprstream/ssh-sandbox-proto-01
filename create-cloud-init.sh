#!/usr/bin/env bash
USER=$1
HOSTADDR=$2
GUESTADDR=$3
WRKTMP=$(mktemp -d)
IMGFILE=$(mktemp -u -p $WRKTMP)
export PATH="/home/guest/go/bin:$PATH"

#set -ex

yq '
  .users[0].name = strenv(USER)
' cloud-init-base/user-data > $WRKTMP/user-data

yq '
  .ethernets.ens3.addresses = [strenv(GUESTADDR)] | 
  .ethernets.ens3.gateway4 = strenv(HOSTADDR)
' cloud-init-base/network-config > $WRKTMP/network-config

mkdosfs -n CIDATA -C ${IMGFILE} 8192 2>/dev/null >/dev/null &&
mcopy -oi ${IMGFILE} -s $WRKTMP/user-data :: &&
mcopy -oi ${IMGFILE} -s cloud-init-base/meta-data :: &&
mcopy -oi ${IMGFILE} -s $WRKTMP/network-config :: &&
echo $IMGFILE || exit 1
