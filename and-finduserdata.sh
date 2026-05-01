blkid | grep /dev/block/sda > /sdcard/blkid.txt
ls -l /dev/block/by-name | grep -e userdata -e ROCKNIX -e STORAGE > /sdcard/blocksbyname.txt
sleep 5 #CHECK blocksbyname.txt!
