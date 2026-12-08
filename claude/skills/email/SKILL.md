---
name: email
description: "Draft an email in Mail.app on this Mac and leave it open for the user to send. Use for /email <recipient> <what to say>."
argument-hint: <recipient> <what to say>
disable-model-invocation: true
---

# Email

Draft the email the user asks for ($ARGUMENTS) in Mail.app on this Mac. Never send it: the user reviews it and presses Send. Mail.app is the only mail client: never look for another or use the box.

1. **Recipient.** Take the address from the request or the conversation. Given only a name, look it up:
   `open -ga Contacts && osascript -e 'tell application "Contacts" to get {name, value of emails} of (every person whose name contains "<name>")'`
   One address: use it. None or several: ask with `AskUserQuestion`.
2. **Write.** Facts come from the request, the conversation and the pages they link (an issue, a doc): open a link when you need its content, and state nothing they do not show.
   - Subject: at most 5 words, naming the topic.
   - Body: `Hi <first name>,`, then only what the recipient must know or do, the ask first. At most 80 words. Polite, never padded: no "I hope you are well", no "I wanted to reach out", no recap of what they already know.
   - Close with `Kind regards,` and `Carlo` on the next line (the usual equivalent in another language).
   - Plain text, per the email rule in CLAUDE.md.
3. **Draft.**
   ```
   osascript ~/.claude/skills/email/draft.applescript "<subject>" "$(cat <<'EOF'
   <body>
   EOF
   )" <address>...
   ```
   It opens the compose window and prints the draft's id.
4. **Report** one line: `Draft open in Mail: to <address>, "<subject>". Not sent.`

Redraft on request: close the old draft, `osascript -e 'tell application "Mail" to close outgoing message id <id> saving no'`, then repeat step 3.
