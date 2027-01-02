# Checklist for human and physical attacks

[Türkçe](../tr/kontrol-listesi.md) | **English**

No program can stop these attacks on its own. [Some commands check](server-check.md) for parts of them, and there is a [ready policy](team-policy.md) for your team. Assign each item to a person and write down the date.

## Phishing, Spear Phishing, Smishing

- [ ] Two-step login is on for every account. Admin accounts use a hardware key or passkey, not SMS.
- [ ] Everyone uses a password manager. It will not fill a password on a fake site, so stop if it does not.
- [ ] Payment and bank account changes are confirmed by calling a number already on file.
- [ ] Links in text messages are not opened. The organisation's address is typed by hand.
- [ ] There is one address for reporting suspicious messages, and everyone knows it.
- [ ] `oneshot web` shows SPF and DMARC in place.

## Pretexting, Baiting, Tailgating

- [ ] IT never asks for a password or a login code, and everyone knows this.
- [ ] Anyone who says "I am calling from support" is called back on a number already on file.
- [ ] USB sticks that are found go to IT and are not plugged in. Autorun is off.
- [ ] Everyone uses their own card at the door, and visitors are escorted.
- [ ] Screens lock when idle, and the server room is locked.

## Evil Twin Wi-Fi, ARP Spoofing, Packet Sniffing

- [ ] Company Wi-Fi uses WPA3 or WPA2-Enterprise. Guests have a separate network.
- [ ] Devices do not connect to open networks automatically.
- [ ] A VPN or mobile data is used on shared networks.
- [ ] DHCP Snooping and Dynamic ARP Inspection are on in managed switches.
- [ ] Admin panels open only over HTTPS or SSH. Telnet and FTP are off.

## Ransomware, Trojan, Keylogger

- [ ] Daily work is done with a non-admin account.
- [ ] Antivirus is on (Microsoft Defender is a good start on Windows) and updates are automatic.
- [ ] Programs come only from the publisher's site or an app store.
- [ ] There are 3 copies of backups on 2 kinds of media, and 1 copy is disconnected.
- [ ] Restoring from backup was tested in the last 3 months (`oneshot restore`).
