# Lumen OS - Fedora-based live ISO kickstart
# The workflow patches the include path and appends the Lumen files in a %post section.
%include /usr/share/spin-kickstarts/fedora-live-base.ks
%include /usr/share/spin-kickstarts/fedora-live-minimization.ks

%packages
# Display + session
xorg-x11-server-Xorg
xorg-x11-drv-libinput
xorg-x11-xinit
lightdm
lightdm-gtk
# Window manager (replaced by lumen-wm later)
openbox
picom
feh
# Toolkit + panel dependencies
python3-gobject
gtk3
libwnck3
xprop
gnome-themes-extra
papirus-icon-theme
adwaita-icon-theme
# Everyday apps
firefox
nemo
gnome-terminal
gedit
gnome-calculator
network-manager-applet
pavucontrol
# Installer
anaconda-live
google-noto-sans-fonts
%end

%post
install -d /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-lumen.conf <<EOT
[Seat:*]
user-session=lumen
autologin-user=liveuser
autologin-session=lumen
EOT
systemctl set-default graphical.target
systemctl enable lightdm
%end
