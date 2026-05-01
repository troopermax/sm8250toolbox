# sm8250toolbox
Helper scripts for ROCKNIX on sm8250

## Uninstalling from an internal installation

Copy these scripts to your device

Next ssh in and cd to where you copied these scripts

I recommend running `dos2unix` on the scripts first just to be sure they don't have Windows line endings and then `chmod +x *.sh` to make them executable

Then you can run the installtoflash.sh script - this will copy these scripts to your flash partition 

Then you reboot and the magic happens - the init hooks post-sysroot.sh and mount-storage.sh will be used during the init process and your device will boot running everything from RAM

You'll find the scripts have been copied to /flash (which is RAM)

Everything else will be reset like a fresh boot, so you'll need to reconfigure network to ssh into your device

Unfortunately it did seem to mount the internal /storage as games-external

So ssh in and run these commands first:

SM8250:~ # umount /storage/roms/

SM8250:~ # umount /storage/games-external

But after that, I ran mount to check and nothing from /dev/sda was mounted

And then I was able to run /flash/uninstallfrominternal.sh (the script spycat provided previously)

## Nuking internal ROCKNIX installation from Android

READ CAREFULLY BEFORE DOING THIS! THESE SCRIPTS HAVE NO SAFE GUARDS! (I'm not responsible if you mess up your device, be sure you know what you're doing!)

and-*.sh script should be run from the "Settings->Handheld Settings->Advanced->Run as Root" option as follows:

First run and-finduserdata.sh as root from Android which will generate /sdcard/blocksbyname.txt - note this is at the root of your Android userdata, not your sdcard! An adb-catblocksbyname.sh is provided for convenience if you are on Linux, you can run this to use adb to cat the blocksbyname.txt file.

BE SURE YOUR PARTITION NUMBERS MATCH BEFORE PROCEEDING! (I'm not responsible if you mess up your device, be sure you know what you're doing!)

This is what I got on Retroid Pocket Flip 2:
```
lrwxrwxrwx 1 root root 16 1970-05-11 01:25 ROCKNIX -> /dev/block/sda24
lrwxrwxrwx 1 root root 16 1970-05-11 01:25 STORAGE -> /dev/block/sda25
lrwxrwxrwx 1 root root 16 1970-05-11 01:25 userdata -> /dev/block/sda23
```
If you got anything different from this, you will need to modify the other scripts before proceeding!

Note to view the blocksbyname.txt on a clean Android installation I had to enable Google Play Services to get Chrome to work to even view a text file, sad!

If the above checked out, you can run and-nuke24.sh as root from Android and it will zero /dev/block/sda24 which hopefully is your ROCKNIX partition!

With internal ROCKNIX nuked, you can once again boot from sdcard and run the uninstallfrominternal.sh from ROCKNIX to wipe/re-expand your Android userdata partition.
