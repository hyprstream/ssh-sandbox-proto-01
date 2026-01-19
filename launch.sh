#!/bin/sh
cd $HOME/guest
HOSTADDR=172.16.254.1
GUESTADDR=172.16.254.2

(tmux has-session -t ssh_session ||
	tmux new-session -d -t ssh_session &&
	tmux new-window -t ssh_session -- ${HOME}/guest/run-hypervisor.sh ${HOSTADDR} ${GUESTADDR}) 2>/dev/null 1>/dev/null

while ! nc -z ${GUESTADDR} 22; do   
	sleep 0.1 # wait for 1/10 of the second before check again
done

ssh -o "UserKnownHostsFile=/dev/null" -o "StrictHostKeyChecking=no" -l ${USER} ${GUESTADDR}

# after ssh disconnect, kill the session
tmux kill-session -t ssh_session
