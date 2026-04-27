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
