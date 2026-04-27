# ROCKNIX init hook to be copied to /flash partition

# Special behavior to run SYSTEM from RAM
# Mounts a tmpfs to /flash with copy of mount-storage.sh
# This allows mount-storage.sh to unmount /flash
umount /sysroot
mkdir /run/flash
mount --move /flash /run/flash
mount -t tmpfs defaults /flash
cp -a /run/flash/*.sh /flash/

echo "Moving SYSTEM and remounting sysroot..."
cp -a /run/flash/SYSTEM /flash/SYSTEM
mount /flash/SYSTEM /sysroot
