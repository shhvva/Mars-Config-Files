[shewa@mars ~]$ sudo cat .config/hypr/scripts/wppicker.sh 
#!/bin/bash
# ~/.config/hypr/scripts/wppicker.sh
# Pick a wallpaper with rofi → swww displays it → matugen sets colors → hyprland reloads

WALLPAPER_DIR="$HOME/Pictures/Teee"
SYMLINK_PATH="$HOME/.config/hypr/current_wallpaper"
SCRIPTS_DIR="$HOME/.config/hypr/scripts"

# Create wallpaper directory if it doesn't exist yet
mkdir -p "$WALLPAPER_DIR"

cd "$WALLPAPER_DIR" || exit 1

# Bail early with a helpful notification if the folder is empty
# find is used here so a missing extension type doesn't falsely trigger the check
if ! find "$WALLPAPER_DIR" -maxdepth 1 \( -name "*.jpg" -o -name "*.png" -o -name "*.gif" -o -name "*.jpeg" \) | grep -q .; then
    notify-send "Wallpaper Picker" "No images found in $WALLPAPER_DIR — add some wallpapers first!"
    exit 1
fi

# Handle filenames with spaces
IFS=$'\n'

SELECTED_WALL=$(
{
    for a in $(ls *.jpg *.png *.gif *.jpeg 2>/dev/null | shuf); do
        printf "%s\0icon\x1f%s/%s\n" "$a" "$WALLPAPER_DIR" "$a"
    done
} | rofi -dmenu -p "Wallpaper"
)

[ -z "$SELECTED_WALL" ] && exit 1

if [ "$SELECTED_WALL" = "🎲 Random" ]; then
    SELECTED_PATH=$(find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.gif" \) \
        | shuf -n 1)
else
    SELECTED_PATH="$WALLPAPER_DIR/$SELECTED_WALL"
fi

awww img "$SELECTED_PATH" \
    --transition-type wipe \
    --transition-duration 1 \
    --transition-fps 60

# 2. Run matugen to generate new color scheme from wallpaper
matugen image "$SELECTED_PATH"

# 3. Convert colors.conf → colors.lua for hyprland.lua
"$SCRIPTS_DIR/gen-colors-lua.sh"

# 4. Update the current_wallpaper symlink (used by hyprlock background)
ln -sf "$SELECTED_PATH" "$SYMLINK_PATH"

# 5. Reload Hyprland so border/accent colors update immediately
hyprctl reload
