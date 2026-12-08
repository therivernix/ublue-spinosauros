SYSTEM_FILES="/ctx/system_files"

# Remove Bluefin keybindings if necessary
# rm -f /etc/dconf/db/distro.d/02-bluefin-keybindings

# Remove preinstalled GNOME extensions
rm -rf "${EXTENSIONS_DIR:?}/"*

# Copy custom system files into the image
cp -avf "${SYSTEM_FILES}/." /
