# Lumen OS - Fedora-based live ISO kickstart (starter)
# Needs: sudo dnf install lorax-lmc-novirt fedora-kickstarts pykickstart
%include /usr/share/spin-kickstarts/fedora-live-base.ks
%include /usr/share/spin-kickstarts/fedora-live-minimization.ks

lang en_US.UTF-8
keyboard us
timezone UTC
rootpw --lock
part / --size=8192 --fstype=ext4

%packages
# Display + session
xorg-x11-server-Xorg
xorg-x11-drv-libinput
xorg-x11-xinit
lightdm
lightdm-gtk
# Phase 1 window manager (replaced by lumen-wm later)
openbox
picom
feh
# Toolkit + panel dependencies
python3-gobject
gtk3
libwnck3
gnome-themes-extra
papirus-icon-theme
adwaita-icon-theme
# Everyday apps (Mint/Windows-like basics)
firefox
nemo
gnome-terminal
gedit
gnome-calculator
network-manager-applet
pavucontrol
blueman
# Installer
anaconda-live
@fonts
google-noto-sans-fonts
%end

%post
# Install Lumen files
install -d /usr/share/lumen /usr/share/xsessions /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-lumen.conf <<EOT
[Seat:*]
user-session=lumen
autologin-user=liveuser
autologin-session=lumen
EOT
systemctl set-default graphical.target
systemctl enable lightdm
%end

%post --nochroot
cp -v lumen-panel.py lumen-session lumen-menu.css $INSTALL_ROOT/usr/share/lumen/
install -m755 lumen-session $INSTALL_ROOT/usr/bin/lumen-session
install -m755 lumen-panel.py $INSTALL_ROOT/usr/bin/lumen-panel
install -m644 lumen.desktop $INSTALL_ROOT/usr/share/xsessions/lumen.desktop
%end
