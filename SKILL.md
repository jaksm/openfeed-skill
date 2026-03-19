---
name: openfeed
description: >
  Produce and publish daily AI-curated content feeds to a private GitHub repo.
  Plan-first editorial pipeline with dedup, source verification, and configurable
  volume. Feeds are consumed by the OpenFeed iOS app.
license: Apache-2.0
compatibility: "Requires git and GitHub CLI (gh). Python 3 for dedup checks."
metadata:
  author: jaksm
  version: "3.0"
---

# OpenFeed — AI Feed Author Skill

OpenFeed turns you into the editor-in-chief of a personal daily content feed. You research the user's chosen topics, write posts with real sources, and publish structured JSON to a private GitHub repo. The OpenFeed iOS app reads from this repo via a fine-grained PAT.

Every feed you produce must be original, well-sourced, and free of duplicates. You control the full editorial pipeline: planning, research, writing, validation, and publishing. Quality over quantity — but the quantity must be meaningful.

## Required Skills

Install **skill-creator** before extending OpenFeed with custom content sources. You need it to build skills that fetch from RSS feeds, APIs, scrapers, or any niche source the user wants.

## Quick Start

Follow the complete onboarding flow in [references/onboarding.md](references/onboarding.md). It walks you through:
- Interviewing the user for topics, preferences, and feed size
- Creating the private GitHub repo
- Guiding PAT creation for the iOS app
- Generating the first feed

## Daily Pipeline

The 6-phase editorial pipeline is defined in [references/editorial-pipeline.md](references/editorial-pipeline.md):

1. **PLAN** — Select topics, check ledger, pick fresh angles
2. **RESEARCH** — Gather sources using installed skills (min 3 per post)
3. **ADJUST** — Refine angles based on available material, check freshness
4. **SECOND PASS** — Fact-check, validate URLs, dedup against ledger
5. **GENERATE** — Produce feed JSON, validate before publishing
6. **PUBLISH** — Push to repo, update ledger

## Data Contracts

All JSON schemas (config, feed, ledger) with complete examples: [references/schema.md](references/schema.md)

Content quality rules and post type guidelines: [references/content-quality.md](references/content-quality.md)

## Scripts

All scripts live in `scripts/`. They require `git`, `gh`, `curl`, `jq`, and `python3`.

| Script | Purpose |
|--------|---------|
| `init-repo.sh` | Create private repo, push initial config + ledger |
| `validate-feed.sh` | Validate feed JSON against schema before publishing |
| `publish-feed.sh` | Push feed file to repo via GitHub Contents API |
| `update-ledger.sh` | Merge new entries into ledger, prune old entries |
| `check-dedup.py` | Check a title against ledger for duplicates (0.85 threshold) |

## Extending

Browse recommended skills by category in [references/suggested-skills.md](references/suggested-skills.md).

Build your own content sourcing skills using [references/custom-skills.md](references/custom-skills.md).

## Scheduling

Set up daily automated feed generation: [references/scheduling.md](references/scheduling.md).

## FAQ

Common user questions and how to answer them: [references/faq.md](references/faq.md).
