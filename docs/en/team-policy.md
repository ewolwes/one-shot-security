# Team security policy

[Türkçe](../tr/ekip-yonergesi.md) | **English**

One page. Fill in the square brackets, print it and have everyone sign. It is for everybody with access to your server or site.

**Organisation:** [name]  **Responsible:** [name]  **Report to:** [phone and email]  **Date:** [date]

## Calls and messages (pretexting, smishing)

1. Passwords, verification codes and SSH keys are given to nobody, not even to a manager, support or the provider.
2. Nothing is done for a caller who says "I am from support". Hang up and call back on the known number or use the provider's panel.
3. Changes of bank details and payments are confirmed by calling the number already on file, never the number in the message.
4. Links in messages are not opened; type the address yourself. If in doubt: `oneshot link "address"`
5. Pressure to act at once does not speed things up. It requires approval by a second person.

## Server (VPS)

1. Two-step login is on for the provider, domain and GitHub accounts, with an app, passkey or hardware key instead of SMS.
2. The server is reached only with a personal SSH key. Keys are not shared and have a passphrase.
3. Keys and accounts of people who leave are removed the same day.
4. `oneshot server` is run once a month and every gap is assigned to a person.
5. Restoring a backup is tested every three months.

## Computer and office (evil twin, baiting, tailgating, keylogger)

1. The screen is locked when you leave your desk. Disks are encrypted.
2. Use mobile data or a VPN instead of shared Wi-Fi.
3. A USB stick you found is not plugged in; hand it to the responsible person.
4. Install programs only from the publisher's site or a store.
5. Everyone enters with their own card, and visitors are accompanied.

## If something looks wrong

1. Report it at once. Nobody is blamed for a false alarm.
2. If you entered a password, change it from another device and close open sessions.
3. Do not switch the server off, logs may be lost. Save them: `oneshot logs export incident.tar.gz`

| Name | Signature | Date |
|---|---|---|
| | | |
| | | |
| | | |
