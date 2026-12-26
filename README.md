# USB-Forensics
Some tooling to help with usb forensics.

Interactive KVM/QEMU + libvirt + virt-manager setup
with optional dedicated USB-controller PCI passthrough
via VFIO.

VM Target: Debian / Debian-based systems

Purpose: Bootstrapping a minimal forensic environment 
for analysis of USB Enabled, Capable 4g LTE Devices/Routers
including those that can potentially run Android
and Android Devices themselves. Originally this 
script was made to target uz801 microcontrollers specifically

## Note 
Passing a USB controller through VFIO removes that controller
from that host. Every USB port belonging to that controller may
run the risk of becoming vulnerable and unavailable to the host.

### Note 2

You might want to install wireshark in the VM and use modprobe 
so you can 'usb monitor' data going back and forth.

### Note 3

We may want to standardize code style among scripts in this repo
