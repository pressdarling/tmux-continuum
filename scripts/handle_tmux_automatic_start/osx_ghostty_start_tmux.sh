#!/usr/bin/env bash

# for "true full screen" call the script with "fullscreen" as the first argument
TRUE_FULL_SCREEN="$1"

# Ghostty uses "Ghostty" as the AppleScript application name. System Events also
# exposes the standard macOS app process as "Ghostty"; keep the strings separate
# in case a packaged build ever differs.
GHOSTTY_APP_NAME="Ghostty"
GHOSTTY_PROCESS_NAME="Ghostty"

start_terminal_and_run_tmux() {
	osascript <<-EOF
	tell application "$GHOSTTY_APP_NAME"
		activate
		delay 0.5
		tell application "System Events" to tell process "$GHOSTTY_PROCESS_NAME"
			if (every window) is {} then
				keystroke "n" using command down
				delay 0.5
			end if
			set frontmost to true
			keystroke "tmux"
			key code 36
		end tell
	end tell
	EOF
}

resize_window_to_full_screen() {
	osascript <<-EOF
	tell application "$GHOSTTY_APP_NAME"
		activate
		tell application "System Events"
			if (every window of process "$GHOSTTY_PROCESS_NAME") is {} then
				keystroke "n" using command down
				delay 0.5
			end if

			tell application "Finder"
				set desktopSize to bounds of window of desktop
			end tell

			set position of front window of process "$GHOSTTY_PROCESS_NAME" to {0, 0}
			set size of front window of process "$GHOSTTY_PROCESS_NAME" to {item 3 of desktopSize, item 4 of desktopSize}
		end tell
	end tell
	EOF
}

resize_to_true_full_screen() {
	osascript <<-EOF
	tell application "$GHOSTTY_APP_NAME"
		activate
		delay 0.5
		tell application "System Events" to tell process "$GHOSTTY_PROCESS_NAME"
			if front window exists then
				try
					tell front window
						if not (value of attribute "AXFullScreen") then
							set value of attribute "AXFullScreen" to true
						end if
					end tell
				on error
					keystroke "f" using {control down, command down}
				end try
			end if
		end tell
	end tell
	EOF
}

main() {
	start_terminal_and_run_tmux
	if [ "$TRUE_FULL_SCREEN" == "fullscreen" ]; then
		resize_to_true_full_screen
	else
		resize_window_to_full_screen
	fi
}
main
