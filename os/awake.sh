# Prevent screen to lock
gsettings set org.gnome.desktop.lockdown disable-lock-screen 'true'
# Let UPower report the lid, so GNOME can turn off the laptop panel when it
# closes (suspend on lid close is disabled through logind below)
if [ -f /etc/UPower/UPower.conf ]; then
    sudo sed -i "/^IgnoreLid=/c IgnoreLid=false" /etc/UPower/UPower.conf
    sudo systemctl try-restart upower
fi

# Use a logind drop-in (survives systemd updates and works regardless of
# where the distro ships the default logind.conf)
sudo mkdir -p /etc/systemd/logind.conf.d
sudo tee /etc/systemd/logind.conf.d/90-ignore-lid.conf > /dev/null << 'EOF'
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
EOF
sudo tee /etc/systemd/logind.conf.d/91-never-sleep.conf > /dev/null << 'EOF'
[Login]
HandlePowerKey=ignore
HandleSuspendKey=ignore
HandleHibernateKey=ignore
IdleAction=ignore
EOF
# Apply without reboot (SIGHUP reloads config, does not end sessions)
sudo systemctl kill -s HUP systemd-logind

# Never suspend when idle (GNOME defaults to suspend on battery, and updates can reset it)
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing'
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-battery-type 'nothing'
# Same for the GDM login screen (it suspends on its own when nobody is logged in)
sudo -u gdm dbus-run-session gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing' 2>/dev/null || true
sudo -u gdm dbus-run-session gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-battery-type 'nothing' 2>/dev/null || true

# Hard guarantee: mask the sleep targets so nothing (GNOME, logind, UPower) can suspend
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
