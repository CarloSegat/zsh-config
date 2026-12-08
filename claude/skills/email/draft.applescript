-- Opens a Mail.app compose window and prints its id. Never sends.
-- osascript draft.applescript <subject> <body> <to address>...
on run argv
	if (count of argv) < 3 then error "usage: osascript draft.applescript <subject> <body> <to address>..."
	tell application "Mail"
		set msg to make new outgoing message with properties {subject:item 1 of argv, content:item 2 of argv, visible:true}
		repeat with i from 3 to count of argv
			make new to recipient at end of to recipients of msg with properties {address:item i of argv}
		end repeat
		activate
		return id of msg
	end tell
end run
