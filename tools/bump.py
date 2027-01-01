"""Yeni arac surumlerini arar ve kilit dosyalarini gunceller. Ozet, stdout'a Markdown olarak yazilir.

Yalniz resmi GitHub surumleri ve resmi Docker imaji kullanilir. En az --min-age
gun beklememis surum alinmaz. Dogrulama tests/upstream.sh ile yapilir.
"""
import argparse
import datetime
import json
import os
import pathlib
import re
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
REPOS = {
    "opengrep": ("opengrep/opengrep", "Opengrep"),
    "gitleaks": ("gitleaks/gitleaks", "Gitleaks"),
    "osv-scanner": ("google/osv-scanner", "OSV-Scanner"),
    "restic": ("restic/restic", "restic"),
}
VERSION = re.compile(r"^v(\d+)\.(\d+)\.(\d+)$")
NOW = datetime.datetime.now(datetime.timezone.utc)


def fetch(url):
    headers = {"User-Agent": "one-shot-security"}
    token = os.environ.get("GH_TOKEN")
    if token and url.startswith("https://api.github.com/"):
        headers["Authorization"] = "Bearer " + token
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=60) as r:
        return json.load(r)


def key(tag):
    return tuple(int(x) for x in VERSION.match(tag).groups())


def newest_release(repo, min_age):
    best = None
    for rel in fetch(f"https://api.github.com/repos/{repo}/releases?per_page=30"):
        if rel["draft"] or rel["prerelease"] or not VERSION.match(rel["tag_name"]):
            continue
        age = NOW - datetime.datetime.fromisoformat(rel["published_at"].replace("Z", "+00:00"))
        if age.days >= min_age and (best is None or key(rel["tag_name"]) > key(best["tag_name"])):
            best = rel
    return best


def bump_tools(min_age, notes, shown):
    path = ROOT / "tools.lock"
    lines = path.read_text().splitlines()
    for tool, (repo, label) in REPOS.items():
        rows = [i for i, line in enumerate(lines) if line.startswith(tool + "\t")]
        old = lines[rows[0]].split("\t")[1]
        rel = newest_release(repo, min_age)
        if rel is None or key(rel["tag_name"]) <= key(old):
            continue
        new = rel["tag_name"]
        assets = {a["name"]: a for a in rel["assets"]}
        changed = {}
        for i in rows:
            _, _, plat, url, _ = lines[i].split("\t")
            name = url.rsplit("/", 1)[1].replace(old[1:], new[1:])
            digest = (assets.get(name) or {}).get("digest") or ""
            if not re.fullmatch(r"sha256:[0-9a-f]{64}", digest):
                notes.append(f"- **{label} {new} alinamadi**: `{name}` bulunamadi. Elle bakilmali.")
                break
            address = f"https://github.com/{repo}/releases/download/{new}/{name}"
            changed[i] = "\t".join([tool, new, plat, address, digest[7:]])
        else:
            for i, line in changed.items():
                lines[i] = line
            shown[label] = new[1:]
            notes.append(f"- {label} {old} -> {new} ([notlar](https://github.com/{repo}/releases/tag/{new}), "
                         f"[duyurular](https://github.com/{repo}/security/advisories))")
    path.write_text("\n".join(lines) + "\n")


def bump_images(min_age, notes, shown):
    path = ROOT / "shield" / "images.lock"
    text = path.read_text()
    lts = re.search(r"^lts\t\S+?:(\d+\.\d+)\.", text, re.M).group(1)
    patterns = {
        "lts": re.compile(rf"^({re.escape(lts)}\.\d+)-nginx-(\d{{12}})-lts$"),
        "guncel": re.compile(r"^(4\.\d+\.\d+)-nginx-(\d{12})$"),
    }
    tags = []
    for name in (lts, "4."):
        for page in (1, 2, 3):
            data = fetch("https://hub.docker.com/v2/repositories/owasp/modsecurity-crs/tags"
                         f"?page_size=100&page={page}&ordering=last_updated&name={name}")
            tags += data["results"]
            if not data.get("next"):
                break
    versions = {}
    for channel, pattern in patterns.items():
        best = None
        for tag in tags:
            m = pattern.match(tag["name"])
            if not m or not tag.get("digest"):
                continue
            built = datetime.datetime.strptime(m[2], "%Y%m%d%H%M").replace(tzinfo=datetime.timezone.utc)
            rank = (tuple(map(int, m[1].split("."))), m[2])
            if (NOW - built).days >= min_age and (best is None or rank > best[0]):
                best = (rank, tag["name"], tag["digest"], m[1])
        old = re.search(rf"^{channel}\t\S+?:((\d+\.\d+\.\d+)-nginx-(\d{{12}})\S*)@", text, re.M)
        versions[channel] = old[2]
        if best and best[0] > (tuple(map(int, old[2].split("."))), old[3]):
            text = re.sub(rf"^{channel}\t.*$", f"{channel}\towasp/modsecurity-crs:{best[1]}@{best[2]}", text, flags=re.M)
            versions[channel] = best[3]
            notes.append(f"- Kalkan `{channel}`: {old[1]} -> {best[1]} "
                         f"([CRS notlari](https://github.com/coreruleset/coreruleset/releases/tag/v{best[3]}))")
    shown["OWASP CRS, ModSecurity (nginx)"] = f"{versions['lts']} LTS, {versions['guncel']}"
    path.write_text(text)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--min-age", type=int, default=7)
    args = parser.parse_args()
    notes, shown = [], {}
    bump_tools(args.min_age, notes, shown)
    bump_images(args.min_age, notes, shown)
    if not any(" -> " in n for n in notes):
        print("\n".join(notes) or "Yeni surum yok.")
        return
    old = (ROOT / "VERSION").read_text().strip()
    major, minor, patch = old.split(".")
    new = f"{major}.{minor}.{int(patch) + 1}"
    (ROOT / "VERSION").write_text(new + "\n")
    for path in [*ROOT.glob("*.md"), *ROOT.glob("docs/**/*.md"), ROOT / "docs" / "project-ci.yml"]:
        if path.name == "CHANGELOG.md":
            continue
        text = before = path.read_text()
        text = text.replace(f"--branch v{old} ", f"--branch v{new} ")
        for label, version in shown.items():
            text = re.sub(rf"^\| {re.escape(label)} \| [^|]+ \|", f"| {label} | {version} |", text, flags=re.M)
        if text != before:
            path.write_text(text)
    log = ROOT / "CHANGELOG.md"
    head, rest = log.read_text().split("\n## ", 1)
    log.write_text(f"{head}\n## {new}\n\n" + "\n".join(notes) + f"\n\n## {rest}")
    print("\n".join(notes))


main()
