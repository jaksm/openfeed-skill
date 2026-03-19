# Editorial Pipeline — 6-Phase Daily Feed Production

Execute these 6 phases in order every time you generate a feed. Do not skip phases.

---

## Phase 1: PLAN

1. Read `config.json` from the repo. Extract topics, postsPerDay, and feedSize.
2. Read `ledger.json` to see what was published in the last 90 days.
3. For each topic, pick an angle that hasn't been covered recently. Check every proposed title against the ledger using `scripts/check-dedup.py`. If similarity ≥ 0.85, choose a different angle.
4. Assign post types for variety. Target mix for a 5-post feed:
   - 1 analysis
   - 1 roundup
   - 1 deep-dive or list
   - 2 news
5. Allocate posts across topics proportional to their priority weights. Higher-priority topics get more posts.
6. Write down the plan: each post's working title, type, topic, and target sources.

---

## Phase 2: RESEARCH

For each planned post:

1. Search for current sources using installed skills (RSS readers, web search, YouTube, etc.). Prefer content from the last 48 hours.
2. Gather a minimum of 3 source candidates per post. You need at least 2 in the final output, but start with more for selection.
3. Read the actual sources — do not just list URLs. Extract key facts, quotes, and data points.
4. Take notes on what each source contributes. Identify the strongest angle supported by the evidence.

If you lack skills for a particular source type, fall back to web search. See [suggested-skills.md](suggested-skills.md) for recommended skills to install.

---

## Phase 3: ADJUST

Review your research output and adjust the plan:

1. **Drop weak posts.** If research found nothing substantial for a planned post, kill it. An empty post padded with filler is worse than fewer posts.
2. **Split rich posts.** If one post has too much material for 400 words, split it into two focused posts.
3. **Fill gaps.** If you're under the target post count after drops, add new posts from topics that had extra material.
4. **Check freshness.** Prioritize sources from the last 48 hours. Older sources are acceptable only if the angle is genuinely new.
5. **Re-check dedup.** Run `scripts/check-dedup.py` again for any new or retitled posts.
6. **Verify type mix.** Ensure you still have variety after adjustments.

---

## Phase 4: SECOND PASS

Quality gate before generation:

1. **Fact-check claims.** For any statistic, funding amount, release version, or date — verify against the source. Do not hallucinate numbers.
2. **Validate source URLs.** Every URL you plan to include must resolve. If you cannot verify a URL works, find an alternative source or remove it.
3. **Dedup against ledger one final time.** Run `scripts/check-dedup.py` for every final title.
4. **Cross-check across today's posts.** No two posts should cover the same story from the same angle.
5. **Verify source count.** Every post must have at least 2 verified sources.

---

## Phase 5: GENERATE

Produce the feed JSON file following the schema in [schema.md](schema.md).

1. Generate a unique kebab-case `id` for each post.
2. Write the `summary` object with up to 6 sections. Each section's `postId` must reference a valid post.
3. Write each post:
   - `body`: Markdown, 150–400 words. Follow rules in [content-quality.md](content-quality.md).
   - `snippet`: 2–3 sentences capturing the key insight.
   - `sources`: Minimum 2, with real URLs. Extract favicon from domain. Include `publishedAt` when available.
   - `tags`: 2–5 lowercase, specific tags.
   - `importance`: 1–5 scale (use 5 sparingly — max 1–2 per feed).
4. For roundup posts, populate the `items` array with title, subtitle, url, and badge.
5. Set `date` to today's date in YYYY-MM-DD format.

**Validate before proceeding:**

```bash
./scripts/validate-feed.sh /path/to/feed.json
```

Fix any errors. Warnings about word count are acceptable but review them.

Run dedup check for every post title:

```bash
python3 scripts/check-dedup.py "Post Title Here" /path/to/ledger.json
```

---

## Phase 6: PUBLISH

1. Push the feed file to the repo:

```bash
./scripts/publish-feed.sh owner/repo 2026-03-19 /path/to/feed.json
```

2. Prepare a ledger entries file (JSON array of new entries):

```json
[
  {"title": "Post Title", "date": "2026-03-19", "postId": "post-id", "hash": "post title lowercase stripped"}
]
```

3. Update the ledger:

```bash
./scripts/update-ledger.sh owner/repo /path/to/new-entries.json
```

4. Confirm success. Check the repo to verify both files were pushed.

If any step fails, diagnose the error. Common issues:
- **401 Unauthorized**: GITHUB_TOKEN is missing or expired
- **409 Conflict**: File was modified concurrently — re-fetch SHA and retry
- **422 Unprocessable**: Malformed base64 or invalid path
