# ROCKNIX init hook to be copied to /flash partition

echo "Unmounting flash partition and mounting tmp storage..."
umount /run/flash
mount -t tmpfs none /storage
