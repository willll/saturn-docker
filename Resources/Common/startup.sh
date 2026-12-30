#!/bin/bash
set -e

# Start SSHD, if root; not when the command is sshd itself: the second one could not bind port 22
if [[ "$EUID" == 0 ]]; then
    # Host keys are made here, not in the image, so that each container has its own
    ssh-keygen -A
    if [[ "${1##*/}" != sshd ]]; then
        service ssh restart
    fi
else
    echo "Not running as root, skipping SSHD start"
fi

. /opt/saturn/common//tools.env
. $SATURN_COMMON/gcc_sh2.env

# Run the main container command
exec "$@"
