#!/usr/bin/env bash

set -x

CONTAINER_NAME=jellyfin-trixie

incus stop $CONTAINER_NAME
incus delete $CONTAINER_NAME

incus launch images:debian/13 $CONTAINER_NAME

incus exec $CONTAINER_NAME -- apt-get update
incus exec $CONTAINER_NAME -- apt-get -y install curl gnupg # software-properties-common

rm jellyfin.gpg
curl -fsSL 'https://repo.jellyfin.org/jellyfin_team.gpg.key' | gpg --dearmor -o jellyfin.gpg

incus file push ./jellyfin.gpg $CONTAINER_NAME/etc/apt/keyrings/jellyfin.gpg -pv
incus file push ./jellyfin.sources $CONTAINER_NAME/etc/apt/sources.list.d/jellyfin.sources -pv

incus exec $CONTAINER_NAME -- apt-get update
incus exec $CONTAINER_NAME -- apt-get -y install jellyfin
incus exec $CONTAINER_NAME -- apt-get -y install nginx

incus file push ./jellyfin.conf $CONTAINER_NAME/etc/nginx/conf.d/jellyfin.conf -pv
incus file push ./jellyfin.crt $CONTAINER_NAME/etc/nginx/ssl/jellyfin.crt -pv
incus file push ./jellyfin.key $CONTAINER_NAME/etc/nginx/ssl/jellyfin.key -pv
incus file push ./ca.crt $CONTAINER_NAME/etc/nginx/ssl/ca.crt -pv

incus config device add $CONTAINER_NAME movies disk source=/srv/nfs/nas/media/movies path=/media/movies
incus config device add $CONTAINER_NAME shows disk source=/srv/nfs/nas/media/shows path=/media/shows

incus file delete $CONTAINER_NAME/etc/nginx/sites-enabled/default -v

incus exec $CONTAINER_NAME -- systemctl restart nginx

incus config set $CONTAINER_NAME boot.autostart=true

# incus profile create bridged
# incus profile device add bridged eth0 nic nictype=bridged parent=br0
incus profile add $CONTAINER_NAME bridged
incus config device override $CONTAINER_NAME eth0 hwaddr='00:16:3E:91:31:07'
incus restart $CONTAINER_NAME

