#!/usr/bin/env python3
"""check-dedup.py — Check a title against the ledger for duplicates.

Usage: python3 check-dedup.py "<title>" <ledger-path>

Exit 0 if no duplicates found.
Exit 1 if a duplicate is found (similarity >= 0.85).
"""

import sys
import json
import re
from difflib import SequenceMatcher

THRESHOLD = 0.85


def normalize(title: str) -> str:
    """Lowercase, strip punctuation and extra whitespace."""
    title = title.lower()
    title = re.sub(r'[^\w\s]', '', title)
    title = re.sub(r'\s+', ' ', title).strip()
    return title


def main():
    if len(sys.argv) < 3:
        print("Usage: python3 check-dedup.py \"<title>\" <ledger-path>")
        sys.exit(2)

    new_title = sys.argv[1]
    ledger_path = sys.argv[2]

    try:
        with open(ledger_path, 'r') as f:
            ledger = json.load(f)
    except FileNotFoundError:
        print(f"ERROR: Ledger file not found: {ledger_path}")
        sys.exit(2)
    except json.JSONDecodeError:
        print(f"ERROR: Invalid JSON in ledger: {ledger_path}")
        sys.exit(2)

    if 'entries' not in ledger:
        print(f"WARNING: No 'entries' key in {ledger_path} — not a valid ledger file.")
        sys.exit(2)

    entries = ledger['entries']
    if not entries:
        print("No ledger entries. No duplicates possible.")
        sys.exit(0)

    normalized_new = normalize(new_title)
    matches = []

    for entry in entries:
        entry_title = entry.get('title', '')
        normalized_entry = normalize(entry_title)

        ratio = SequenceMatcher(None, normalized_new, normalized_entry).ratio()

        if ratio >= THRESHOLD:
            matches.append({
                'title': entry_title,
                'date': entry.get('date', 'unknown'),
                'postId': entry.get('postId', 'unknown'),
                'similarity': round(ratio, 3)
            })

    if matches:
        print(f"DUPLICATE DETECTED for: \"{new_title}\"")
        print()
        for m in sorted(matches, key=lambda x: x['similarity'], reverse=True):
            print(f"  {m['similarity']:.1%} match: \"{m['title']}\"")
            print(f"         date: {m['date']}, postId: {m['postId']}")
        sys.exit(1)
    else:
        print(f"No duplicates found for: \"{new_title}\"")
        sys.exit(0)


if __name__ == '__main__':
    main()
