#!/usr/bin/env bash

echo "Installing these scripts to the /flash partition..."
mount -o remount,rw /flash
cp -a *.sh /flash/
sync
mount -o remount,ro /flash
echo "DONE!"
