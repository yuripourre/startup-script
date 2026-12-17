# Create Empty File option
touch ~/Templates/Empty\ File

# Show Minimize and Maximize buttons
gsettings set org.gnome.desktop.wm.preferences button-layout ":minimize,maximize,close"

# Show day of the week, number and seconds
gsettings set org.gnome.desktop.interface clock-show-date true
gsettings set org.gnome.desktop.interface clock-show-seconds true
gsettings set org.gnome.desktop.interface clock-show-weekday true

# Change screenshots folder (Removed in newer Fedora versions)
#gsettings set "org.gnome.gnome-screenshot" "auto-save-directory" "~/Pictures"

# Change recording time to 10 minutes (ctrl+alt+shift+r)  (Removed in newer Fedora versions)
#gsettings set org.gnome.settings-daemon.plugins.media-keys max-screencast-length 600

# Increase number of retained kernels to 8
export RETAINED_KERNELS_CONFIG=installonly_limit
export NUM_KERNELS=8
export DNF_CONFIG=/etc/dnf/dnf.conf

sudo sed -Ei "s/(installonly_limit=).*/\1$NUM_KERNELS/" /etc/dnf/dnf.conf
