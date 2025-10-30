#!/usr/bin/env bash

set -x

CONTAINER_NAME=jellyfin-trixie

HOST_VIDEO=$(grep video /etc/group | cut -d: -f3)
HOST_RENDER=$(grep render /etc/group | cut -d: -f3)
incus exec $CONTAINER_NAME -- groupadd -g $HOST_VIDEO host_video
incus exec $CONTAINER_NAME -- groupadd -g $HOST_RENDER host_render
incus exec $CONTAINER_NAME -- usermod -aG host_video jellyfin
incus exec $CONTAINER_NAME -- usermod -aG host_render jellyfin
incus stop $CONTAINER_NAME
incus config device add $CONTAINER_NAME dri disk source=/dev/dri path=/dev/dri
incus start $CONTAINER_NAME
