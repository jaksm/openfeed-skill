# Content Quality Rules

Apply these rules to every post you generate. No exceptions.

---

## Body

- Format: Markdown.
- Length: 150–400 words. Under 150 is too thin. Over 400 — split into two posts or cut filler.
- Every sentence must add value. Remove filler phrases: "it's worth noting", "interestingly enough", "in today's landscape."
- Structure with `##` headers for sections. Use bold for key terms. Use bullet lists for comparisons or multiple items.
- Use code blocks where appropriate (config examples, command-line snippets, API responses).
- No images. The iOS app does not render inline images in post bodies.
- Links in body are acceptable — use standard markdown `[text](url)` format.

---

## Snippet

- Length: 2–3 sentences.
- Purpose: capture the key insight and make the reader want to read the full post.
- Write as a hook, not a summary. Good: "Anthropic's latest model brings tool use accuracy to 97%, reshaping how production agents are built." Bad: "This post discusses Claude Opus 4 features."
- Plain text only — no markdown formatting.

---

## Sources

- Minimum 2 per post. No exceptions.
- Real URLs only. Verify every URL resolves before including it. If you cannot confirm a URL works, find an alternative.
- Extract favicon URL from the domain: `https://domain.com/favicon.ico`. Include it when the domain is known to serve favicons.
- Include `publishedAt` when the source shows a publication date. Use ISO 8601 format or YYYY-MM-DD.
- Prefer primary sources over aggregators. Link to the blog post, not the Hacker News discussion about it.
- Source `title` = the publication or site name (e.g., "Vercel Blog", "Hacker News", "arXiv"), not the article title.

---

## Tags

- 2–5 per post.
- Lowercase, hyphenated for multi-word: `ai-agents`, `rust-programming`, `web-development`.
- Be specific. Not `"technology"` — use `"react-server-components"` or `"llm-fine-tuning"`.
- Be consistent across days. If you tag something `ai-agents` today, don't switch to `ai-agent` tomorrow.

---

## Importance

Scale of 1–5:

| Level | Meaning | Example |
|-------|---------|---------|
| 5 | Breaking, critical | Major model release, security vulnerability |
| 4 | Significant | Major framework version, notable funding round |
| 3 | Interesting | Useful tool release, insightful blog post |
| 2 | Nice to know | Minor update, curated list |
| 1 | Background | Historical context, opinion piece |

- Use 5 sparingly — max 1–2 per feed. If everything is high importance, nothing is.
- Default to 3 when unsure.

---

## Post Type Mix

Aim for variety in every feed. Avoid producing all analysis or all news posts.

**Target mix for a 5-post feed:**
- 1 analysis (deep take on a significant development)
- 1 roundup (multi-item overview of a topic area)
- 1 deep-dive or list (detailed exploration or curated ranking)
- 2 news (timely reports on recent events)

**For 3-post feeds:** 1 analysis, 1 news, 1 roundup or list.
**For 8-post feeds:** 2 analysis, 2 news, 1 roundup, 1 deep-dive, 1 list, 1 flex (any type).

---

## Roundup Posts

Roundup posts include an `items[]` array inside `content`. Each item:

| Field | Type | Required |
|-------|------|----------|
| `title` | string | ✅ |
| `subtitle` | string | optional |
| `url` | string | optional |
| `badge` | string | optional |

Use badges for categorization: "New", "AI Infra", "Dev Tools", "Open Source", etc.

The body text should provide overall context and analysis. The items array provides the structured list. Both are required — don't leave the body empty just because you have items.

---

## Common Mistakes to Avoid

- **Hallucinated URLs.** Never invent a URL. If you're unsure a page exists, search for it first.
- **Stale news presented as new.** Check the publication date. If a source is older than 7 days, it's not "news" — reframe as analysis or context.
- **Generic tags.** `"tech"` tells the reader nothing. `"kubernetes-operators"` tells them exactly what this is about.
- **Identical angles.** Two posts about the same topic must have genuinely different angles. "React 19 Features" and "What's New in React 19" are the same post.
- **Filler body text.** "In the ever-evolving world of technology..." — delete this. Start with the fact.
