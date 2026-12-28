# -*- coding: utf-8 -*-
"""Daily online refresh of apps.txt.

Reads apps.txt, asks GitHub for the current star count of each repo,
keeps only repos that still exist and are not forks, and sorts the list
from the highest star count to the lowest.

Safety rules:
- A network or server error stops the update. No app is removed and the
  file is not rewritten.
- Only a clear "not found" answer (404/410) or a fork removes an app.
- If the number of apps goes down, the file is not rewritten.
"""
import json
import os
import sys
import urllib.error
import urllib.request

PATH = "apps.txt"
TOKEN = os.environ.get("GITHUB_TOKEN", "")


class NotFound(Exception):
    """The repo is gone (404/410)."""


def api(url):
    req = urllib.request.Request(url)
    req.add_header("User-Agent", "tarah-updater")
    req.add_header("Accept", "application/vnd.github+json")
    if TOKEN:
        req.add_header("Authorization", "Bearer " + TOKEN)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.loads(r.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        if e.code in (404, 410):
            raise NotFound(url)
        raise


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
    removed = []
    for p in lines:
        repo = p[1].strip()
        try:
            info = api("https://api.github.com/repos/" + repo)
        except NotFound:
            removed.append(repo)
            continue
        except Exception as e:
            # Network error, timeout, rate limit, server error, bad reply:
            # stop and keep the old file as it is.
            print("network error on %s: %s" % (repo, e))
            print("update cancelled, apps.txt not changed")
            sys.exit(0)
        if info.get("fork"):
            removed.append(repo)
            continue
        stars = int(info.get("stargazers_count", 0) or 0)
        kept.append((stars, p))

    if len(kept) < len(lines):
        print("apps went down from %d to %d" % (len(lines), len(kept)))
        print("removed:", ", ".join(removed))
        print("apps.txt not changed")
        sys.exit(0)

    kept.sort(key=lambda x: -x[0])

    with open(PATH, "w", encoding="utf-8", newline="\n") as f:
        for _, p in kept:
            f.write("\t".join(p) + "\n")

    print("updated apps:", len(kept))


if __name__ == "__main__":
    main()
