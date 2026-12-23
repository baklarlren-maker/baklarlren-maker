#!/usr/bin/env python3
"""Append a new public repository card row cleanly into baklarlren-maker/README.md.

Usage:
    uv run python scripts/add_public_repo.py --repo baklarlren-maker/my-new-repo --domain "AI工具" --stars 4 --highlight "一句话亮点" --stack "Python · Markdown"
"""
from __future__ import annotations

import argparse
from pathlib import Path

ANCHOR = "<!-- FUTURE_REPOS_ANCHOR -->"


def main() -> None:
    parser = argparse.ArgumentParser(description="Add a new featured public repo to Profile README")
    parser.add_argument("--repo", required=True, help="owner/repo, e.g. baklarlren-maker/new-tool")
    parser.add_argument("--domain", required=True, help="Domain label")
    parser.add_argument("--stars", type=int, default=4, choices=[3, 4, 5])
    parser.add_argument("--highlight", required=True, help="One-sentence highlight")
    parser.add_argument("--stack", required=True, help="Real file/tech stack")
    args = parser.parse_args()

    readme = Path(__file__).resolve().parent.parent / "README.md"
    text = readme.read_text(encoding="utf-8")
    if ANCHOR not in text:
        raise SystemExit(f"Anchor {ANCHOR} not found in README.md")
    if args.repo in text:
        raise SystemExit(f"Repository {args.repo} already listed in README.md")

    label = {5: "必读推荐", 4: "强推探索", 3: "精选归档"}[args.stars]
    row = f"| **{'⭐' * args.stars} {label}** | [**`{args.repo}`**](https://github.com/{args.repo}) | {args.domain} | {args.highlight} | {args.stack} |"
    updated = text.replace(ANCHOR, f"{row}\n{ANCHOR}", 1)
    readme.write_text(updated, encoding="utf-8")
    print(f"[ADDED] {args.repo} -> {readme}")


if __name__ == "__main__":
    main()
