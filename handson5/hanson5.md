# Handson 5: Booting Linux on Raspberry Pi 3 Model B via U-Boot

**Task:** loading kernel from SD Card   
**Target Hardware:** Raspberry Pi 3 Model B (Broadcom BCM2837, 64-bit ARMv8)  
**Reference Specification:** [Build and Boot U-Boot and Linux on a Raspberry Pi 3 Model B+](https://www.thegoodpenguin.co.uk/blog/build-boot-linux-on-raspberry-pi-3-model-b/) (note: i used slightly different commands as i have a model B -not model B+- raspberry pi 3)

---


### Prerequisites & Layout
* **SD Card Partition 1 (FAT):** Contains `kernel8.img`, `Image` , `bcm2837-rpi-3-b.dtb`, and the firmware files (`bootcode.bin`, `start.elf`, `fixup.dat` `config.txt`)
* **SD Card Partition 2 (ext4):** Contains the Buildroot-generated Root File System (`rootfs`).
* **Display Output:** HDMI monitor connected directly to the Pi (`tty1`).

---

## Step-by-Step Implementation

### Building needed files

- Started by getting `linaro` toolchain to build 64bit binaries, unpacking it and temporarily putting it in the system's path:

```bash
wget https://releases.linaro.org/components/toolchain/binaries/latest-7/aarch64-linux-gnu/gcc-linaro-7.5.0-2019.12-x86_64_aarch64-linux-gnu.tar.xz
mkdir tools
tar -xf gcc-linaro-7.5.0-2019.12-x86_64_aarch64-linux-gnu.tar.xz -C ~/tools
export PATH=~/tools/gcc-linaro-7.5.0-2019.12-x86_64_aarch64-linux-gnu/bin:$PATH

```

![toolchain](./ss/toolchain.png)
![toolchain2](./ss/toolchain-1.png)


- clonned uboot , configured it for my Raspberry Pi and built a u-boot.bin binary:

```bash
git clone git://git.denx.de/u-boot.git
cd u-boot
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- rpi_3_b_plus_defconfig
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu
cd ..
```

![uboot](./ss/uboot.png)

while building this image however i kept getting errors that `aarch64-linux` libraries weren't found, turns out there was a difference in naming, so i linked all libraries to their expected names locally

![aarch erro fix](./ss/local-linking-error.png)


- grabbed latest mainline kernel, built `Image` binary, and a `bcm2837-rpi-3-b.dtb` device tree file, this took the longest build time

```bash
git clone git://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git --depth=1
cd linux
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j$(nproc)
cd ..
```


![linux kernel build](./ss/linux.png)

![linux kernel build2](./ss/linux-1.png)

- built a filesystem using `buildroot`

```bash
wget https://buildroot.org/downloads/buildroot-2026.05-rc1.tar.gz
tar -xf buildroot-2026.05-rc1.tar.gz
cd buildroot-2026.05-rc1
make raspberrypi3_64_defconfig
make
cd ..
```

![Buildroot build](./ss/buildroot.png)

![Buildroot build1](./ss/buildroot-1.png)

![Buildroot build2](./ss/buildroot-2.png)

![Buildroot build3](./ss/buildroot-3.png)


- obtained needed `bootcode.bin`, `start.elf` and `fixup.dat` files 

```bash
wget https://github.com/raspberrypi/firmware/archive/master.zip # bff705fffe59ad3eea33999beb29c3f26408de40
unzip master.zip
```


![master.zip](./ss/wget.png)


## Sd Card Preparation

- created partitioning options file :

```bash
nano rpilayout
```

![rpilayout](./ss/rpilayout.png)

- detected sd card block

```bash
lsblk
```

![sdblk](./ss/sdlsblk.png)

- Formatted sd card 

```bash
umount /dev/sdb
sudo mkfs.ext4 /dev/sdb
```

- used sfdisk to partition sd card with `rpilayout`'s patitions, formatted partition 1 (boot partition) to be a FAT partition

```bash

sudo sfdisk /dev/sdb < rpilayout 
sudo mkfs.vfat /dev/sdb1

```

- created a config.txt file with these configurations:

```bash
enable_uart=1
kernel=kernel8.bin
arm_64bit=1
core_freq=250
```

- Started copying built images, needed files to the card

![cp,dd](./ss/dd.png)

![cp2, config](./ss/firmware,config.png)


## Booting

- connected raspberry pi using hdmi to a screen, inserted sd card, then powered on :


- Set env variables in u-boot, used console `tty1` for hdmi connection :

```bash
setenv bootcmd 'fatload mmc 0 ${kernel_addr_r} Image ; fatload mmc 0 ${fdt_addr_r} bcm2837-rpi-3-b.dtb ; booti ${kernel_addr_r} - ${fdt_addr_r}'
setenv bootargs 'console=tty1 rootwait root=/dev/mmcblk0p2'
saveenv

```

![boot1](./ss/boot.jpg)

- Realized i copied `kernel8.img` as `kernel.8img` accidentally so i recopied it, started again, set boot options manually :

```bash
fatload mmc 0 ${kernel_addr_r} Image
fatload mmc 0 ${fdt_addr_r} bcm2837-rpi-3-b.dtb

```
- made sure there were no device tree connection errors using `fdt boardsetup` after setting its address:
 
```bash
fdt addr ${fdt_addr_r}
fdt boardsetup
```

- set env vars again just in case and then booted using `booti`:

```bash
booti ${kernel_addr_r} - ${fdt_addr_r}
```

![boot2](./ss/boot2.jpg)

- Rebooted to make sure env variables were still set, and it started kernel successfully

![boot3](./ss/boot3.jpg)



