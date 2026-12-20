# Lumen OS - self-contained Fedora live ISO kickstart (no %include needed)
# The workflow appends the Lumen files (panel, session, css) in a final %post section.

lang en_US.UTF-8
keyboard us
timezone UTC
selinux --disabled
firewall --enabled --service=mdns
xconfig --startxonboot
zerombr
clearpart --all
part / --size=8192 --fstype=ext4
services --enabled=NetworkManager --disabled=sshd
network --bootproto=dhcp --device=link --activate
rootpw --lock --iscrypted locked
shutdown

repo --name=fedora --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=fedora-$releasever&arch=$basearch
repo --name=updates --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=updates-released-f$releasever&arch=$basearch
url --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=fedora-$releasever&arch=$basearch

%packages --ignoremissing
# --- base system and live-boot plumbing ---
@core
@fonts
@hardware-support
@base-x
kernel
kernel-modules
kernel-modules-extra
dracut-live
-dracut-config-rescue
livesys-scripts
glibc-all-langpacks
NetworkManager
NetworkManager-wifi
# --- bootloader pieces the ISO builder needs ---
syslinux
syslinux-nonlinux
grub2-pc
grub2-efi-x64
grub2-efi-x64-cdboot
shim-x64
efibootmgr
memtest86+
# --- installer ---
anaconda
anaconda-live
isomd5sum
# --- Lumen desktop ---
xorg-x11-server-Xorg
xorg-x11-drv-libinput
xorg-x11-xinit
xorg-x11-utils
lightdm
lightdm-gtk
openbox
picom
feh
python3-gobject
gtk3
libwnck3
gnome-themes-extra
papirus-icon-theme
adwaita-icon-theme
google-noto-sans-fonts
# --- everyday apps ---
firefox
nemo
gnome-terminal
gedit
gnome-calculator
network-manager-applet
pavucontrol
%end

%post
# live-session services (creates the "liveuser" account)
systemctl enable --force livesys.service livesys-late.service || true

# boot into the graphical login, auto-logging into the Lumen session
install -d /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-lumen.conf <<EOT
[Seat:*]
user-session=lumen
autologin-user=liveuser
autologin-session=lumen
EOT
systemctl set-default graphical.target
systemctl enable lightdm.service || true

# no rescue kernel on a live image
rm -f /boot/*-rescue* 2>/dev/null || true
%end
