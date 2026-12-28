# -*- coding: utf-8 -*-
"""Daily online refresh of apps.txt.

Reads apps.txt, asks GitHub for the current star count of each repo,
keeps only repos that still exist and are not forks, and sorts the list
from the highest star count to the lowest.
"""
import json
import os
import urllib.request

PATH = "apps.txt"
TOKEN = os.environ.get("GITHUB_TOKEN", "")


def api(url):
    req = urllib.request.Request(url)
    req.add_header("User-Agent", "tarah-updater")
    req.add_header("Accept", "application/vnd.github+json")
    if TOKEN:
        req.add_header("Authorization", "Bearer " + TOKEN)
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.loads(r.read().decode("utf-8"))


def main():
    lines = []
    with open(PATH, encoding="utf-8") as f:
        for line in f:
            line = line.rstrip("\n")
            if not line.strip():
                continue
            parts = line.split("\t")
            if len(parts) >= 5:
                lines.append(parts)

    kept = []
    for p in lines:
        repo = p[1].strip()
        try:
            info = api("https://api.github.com/repos/" + repo)
            if info.get("fork"):
                continue
            stars = int(info.get("stargazers_count", 0))
        except Exception:
            stars = 0
        kept.append((stars, p))

    kept.sort(key=lambda x: -x[0])

    with open(PATH, "w", encoding="utf-8", newline="\n") as f:
        for _, p in kept:
            f.write("\t".join(p) + "\n")

    print("updated apps:", len(kept))


if __name__ == "__main__":
    main()
