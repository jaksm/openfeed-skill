# Schema — JSON Contracts

All JSON files live in the user's private GitHub repo. These schemas are the contract between you (the agent) and the OpenFeed iOS app. If the JSON doesn't match, the app breaks.

---

## config.json

Lives at the repo root. Created during onboarding, updated when the user changes preferences.

### Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `feedId` | string (UUID) | ✅ | Unique feed identifier. Generate with `uuidgen`. |
| `feedName` | string | ✅ | Display name shown in the app. |
| `feedEmoji` | string | ✅ | Single emoji for the feed. |
| `feedSize` | string | ✅ | `"small"` \| `"medium"` \| `"large"` |
| `postsPerDay` | number | ✅ | `3` (small) \| `5` (medium) \| `8` (large) |
| `agentFeedTime` | string | ✅ | HH:MM in 24h format. When you generate the feed. |
| `topics` | array | ✅ | Array of topic objects (see below). |
| `createdAt` | string | ✅ | ISO 8601 timestamp of feed creation. |

### Topic Object

| Field | Type | Required |
|-------|------|----------|
| `name` | string | ✅ |
| `description` | string | ✅ |
| `priority` | number (1–5) | ✅ |

### Example

```json
{
  "feedId": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "feedName": "Morning Pulse",
  "feedEmoji": "⚡",
  "feedSize": "medium",
  "postsPerDay": 5,
  "agentFeedTime": "08:00",
  "topics": [
    {
      "name": "AI & Agents",
      "description": "LLM releases, agent frameworks, prompt engineering, AI tooling",
      "priority": 5
    },
    {
      "name": "Web Development",
      "description": "React, Next.js, TypeScript, browser APIs, frontend trends",
      "priority": 4
    },
    {
      "name": "Startups & Products",
      "description": "Launches, funding, indie hackers, product strategy",
      "priority": 3
    }
  ],
  "createdAt": "2026-03-19T08:00:00Z"
}
```

---

## feed/{YYYY-MM-DD}.json

One file per day in the `feed/` directory. Immutable once published (exception: same-day corrections before the app fetches).

### Root Object

| Field | Type | Required |
|-------|------|----------|
| `date` | string (YYYY-MM-DD) | ✅ |
| `summary` | object | ✅ |
| `posts` | array of Post | ✅ |

### Summary Object

| Field | Type | Required |
|-------|------|----------|
| `title` | string | ✅ |
| `sections` | array (1–6 items) | ✅ |

Each section: `{ "label": string, "emoji": string, "postId": string }`. Every `postId` MUST reference a valid `posts[].id` in the same file.

### Post Object

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `id` | string | ✅ | Unique within feed, kebab-case |
| `type` | string | ✅ | `"analysis"` \| `"roundup"` \| `"deep-dive"` \| `"list"` \| `"news"` |
| `title` | string | ✅ | Clear, descriptive, non-empty |
| `snippet` | string | ✅ | 2–3 sentences. Feed card preview. |
| `content` | object | ✅ | See below |
| `tags` | array of string | ✅ | 2–5 lowercase tags |
| `importance` | number (1–5) | ✅ | 5 = critical, 3 = interesting, 1 = nice-to-know |
| `metadata` | object | optional | Freeform metadata (author, category, etc.) |

### Content Object

| Field | Type | Required |
|-------|------|----------|
| `body` | string | ✅ | Markdown, 150–400 words |
| `sources` | array of Source | ✅ | Minimum 2 per post |
| `readingTime` | number | optional | Estimated minutes |

### Source Object

| Field | Type | Required |
|-------|------|----------|
| `title` | string | ✅ |
| `url` | string | ✅ |
| `favicon` | string | optional | `https://domain.com/favicon.ico` |
| `publishedAt` | string | optional | ISO 8601 or YYYY-MM-DD |

### Roundup Post — Additional Fields

Roundup-type posts include an `items` array inside `content`:

```json
"content": {
  "body": "...",
  "sources": [...],
  "items": [
    {
      "title": "Item headline",
      "subtitle": "Brief context",
      "url": "https://example.com/article",
      "badge": "New"
    }
  ]
}
```

### Complete Example

```json
{
  "date": "2026-03-19",
  "summary": {
    "title": "Wednesday Briefing",
    "sections": [
      { "label": "AI & Agents", "emoji": "🤖", "postId": "claude-opus-4-analysis" },
      { "label": "Web Dev", "emoji": "🌐", "postId": "nextjs-16-features" },
      { "label": "Startups", "emoji": "🚀", "postId": "startup-funding-roundup" }
    ]
  },
  "posts": [
    {
      "id": "claude-opus-4-analysis",
      "type": "analysis",
      "title": "Claude Opus 4: What Changes for Agent Builders",
      "snippet": "Anthropic's latest model brings extended thinking and tool use improvements that reshape how production agents are built. Here's what matters.",
      "content": {
        "body": "## The Big Picture\n\nAnthropic released Claude Opus 4 with significant improvements to extended thinking, tool use reliability, and context window management. For agent builders, this is the most consequential model update since Opus 3.\n\n## What's New\n\n**Extended thinking** now runs up to 128K tokens internally before responding. In practice, this means complex multi-step tasks — code generation, research synthesis, planning — produce noticeably better results on first attempt.\n\n**Tool use** accuracy jumped from ~92% to ~97% on Anthropic's internal benchmarks. Fewer malformed tool calls means fewer retry loops in production agents.\n\n**Context management** got smarter. The model is better at tracking which parts of a long context are most relevant, reducing the \"lost in the middle\" problem that plagued earlier versions.\n\n## What It Means\n\nIf you're building agents that chain multiple tool calls, Opus 4 reduces the error cascade problem significantly. A 5-step tool chain that previously had a ~70% end-to-end success rate now lands closer to ~85%.\n\nThe extended thinking improvement is most visible in planning tasks. Agents that generate multi-step plans before executing them will see the biggest gains.\n\n## Bottom Line\n\nUpgrade your agent configs to Opus 4 for anything that requires reasoning over tool results. Keep Sonnet for high-throughput, simpler tasks where latency matters more than depth.",
        "sources": [
          {
            "title": "Anthropic Blog",
            "url": "https://anthropic.com/news/claude-opus-4",
            "favicon": "https://anthropic.com/favicon.ico",
            "publishedAt": "2026-03-19"
          },
          {
            "title": "Simon Willison's Weblog",
            "url": "https://simonwillison.net/2026/Mar/19/opus-4/",
            "favicon": "https://simonwillison.net/favicon.ico",
            "publishedAt": "2026-03-19"
          }
        ],
        "readingTime": 3
      },
      "tags": ["claude", "anthropic", "ai-agents", "llm-models"],
      "importance": 5
    },
    {
      "id": "nextjs-16-features",
      "type": "news",
      "title": "Next.js 16 RC: Partial Prerendering Goes Stable",
      "snippet": "The headline feature of Next.js 16 is PPR moving from experimental to stable. Faster cold starts and smarter streaming for production apps.",
      "content": {
        "body": "## What Shipped\n\nVercel released the Next.js 16 Release Candidate with Partial Prerendering (PPR) as a stable feature. PPR lets you combine static and dynamic rendering in a single route — the static shell loads instantly while dynamic parts stream in.\n\n## Why It Matters\n\nBefore PPR, you had to choose between static generation (fast but stale) or server-side rendering (fresh but slow initial load). PPR eliminates this tradeoff. The static parts of your page are served from the CDN edge, while dynamic content streams from the server.\n\n## Migration\n\nIf you're on Next.js 15 with `experimental.ppr`, remove the experimental flag and set `ppr: true` in your route config. The API surface is unchanged — Suspense boundaries still define the static/dynamic split.\n\n## Other Changes\n\n- **Turbopack** is now the default bundler (dev and production)\n- **React 19.1** support with improved server component streaming\n- **Built-in analytics** for Core Web Vitals without third-party packages",
        "sources": [
          {
            "title": "Vercel Blog",
            "url": "https://nextjs.org/blog/next-16-rc",
            "favicon": "https://nextjs.org/favicon.ico",
            "publishedAt": "2026-03-18"
          },
          {
            "title": "GitHub Release",
            "url": "https://github.com/vercel/next.js/releases/tag/v16.0.0-rc.1",
            "publishedAt": "2026-03-18"
          }
        ],
        "readingTime": 2
      },
      "tags": ["nextjs", "react", "web-development", "vercel"],
      "importance": 4
    },
    {
      "id": "rust-async-deep-dive",
      "type": "deep-dive",
      "title": "Understanding Rust's New Async Closures",
      "snippet": "Rust 1.85 stabilized async closures, closing a long-standing ergonomics gap. A practical guide to where and how they simplify async code.",
      "content": {
        "body": "## The Problem Before\n\nBefore async closures, combining closures with async code in Rust required awkward workarounds. You'd create an async block inside a closure, manually pin futures, or use helper crates. The result was verbose and hard to read.\n\n## What Changed\n\nRust 1.85 stabilized `async ||` syntax. You can now write:\n\n```rust\nlet fetch = async |url: &str| {\n    let response = reqwest::get(url).await?;\n    response.text().await\n};\n```\n\nThis compiles to a closure that returns a `Future` — no boxing, no pinning, no ceremony.\n\n## Where This Shines\n\n**Iterator adapters** are the biggest win. Chaining `.map(async |item| ...)` with stream combinators is now natural. Previously this required `futures::stream::iter` plus manual future management.\n\n**Callback-heavy APIs** like event handlers, middleware chains, and retry wrappers become significantly cleaner. Any API that takes `FnOnce` / `FnMut` now smoothly accepts async variants.\n\n## Caveats\n\nAsync closures capture their environment like regular closures, but the borrow checker is stricter about lifetimes across `.await` points. If you hit lifetime issues, extract the captured data into owned values before the async closure.\n\n## Recommendation\n\nStart using `async ||` in new code immediately. For existing codebases, refactor the most verbose async-closure workarounds first — iterator chains and middleware stacks will benefit most.",
        "sources": [
          {
            "title": "Rust Blog",
            "url": "https://blog.rust-lang.org/2026/03/15/Rust-1.85.0.html",
            "favicon": "https://blog.rust-lang.org/favicon.ico",
            "publishedAt": "2026-03-15"
          },
          {
            "title": "Without Boats",
            "url": "https://without.boats/blog/async-closures-stabilized/",
            "publishedAt": "2026-03-16"
          }
        ],
        "readingTime": 4
      },
      "tags": ["rust-programming", "async", "language-features"],
      "importance": 3
    },
    {
      "id": "startup-funding-roundup",
      "type": "roundup",
      "title": "This Week in Startup Funding",
      "snippet": "Five notable raises from the past week — AI infrastructure, developer tools, and a surprise in climate tech.",
      "content": {
        "body": "## Weekly Roundup\n\nA busy week in startup funding with several notable raises across AI, developer tools, and climate technology.\n\nThe biggest story is **Pydantic's Series A** — the Python validation library team raised $17M to build commercial tooling around their open-source ecosystem. It's a bet that the \"open-source company\" model still works when you own a critical piece of the AI stack.\n\n**Warp** closed a $50M Series B for their AI-native terminal. The thesis: as developers increasingly work through AI agents, the terminal needs to be agent-aware, not just human-friendly.\n\nOn the climate side, **Watershed's Series C** at $100M signals continued institutional interest in carbon accounting infrastructure, despite the broader cleantech slowdown.",
        "sources": [
          {
            "title": "TechCrunch",
            "url": "https://techcrunch.com/2026/03/18/startup-funding-roundup/",
            "favicon": "https://techcrunch.com/favicon.ico",
            "publishedAt": "2026-03-18"
          },
          {
            "title": "Crunchbase News",
            "url": "https://news.crunchbase.com/venture/weekly-funding-recap-march-2026/",
            "publishedAt": "2026-03-18"
          }
        ],
        "items": [
          {
            "title": "Pydantic — $17M Series A",
            "subtitle": "Commercial tooling for the Python validation ecosystem",
            "url": "https://pydantic.dev/blog/series-a",
            "badge": "AI Infra"
          },
          {
            "title": "Warp — $50M Series B",
            "subtitle": "AI-native terminal for developer productivity",
            "url": "https://warp.dev/blog/series-b",
            "badge": "Dev Tools"
          },
          {
            "title": "Watershed — $100M Series C",
            "subtitle": "Enterprise carbon accounting platform",
            "url": "https://watershed.com/blog/series-c",
            "badge": "Climate"
          },
          {
            "title": "Modal — $30M Series A",
            "subtitle": "Serverless GPU compute for AI workloads",
            "url": "https://modal.com/blog/series-a",
            "badge": "AI Infra"
          },
          {
            "title": "Inngest — $12M Series A",
            "subtitle": "Event-driven background job orchestration",
            "url": "https://inngest.com/blog/series-a",
            "badge": "Dev Tools"
          }
        ],
        "readingTime": 3
      },
      "tags": ["startups", "funding", "venture-capital"],
      "importance": 3
    },
    {
      "id": "top-cli-tools-2026",
      "type": "list",
      "title": "5 CLI Tools That Replaced My GUI Apps",
      "snippet": "A curated list of terminal tools that are faster and more capable than their graphical counterparts. All open source.",
      "content": {
        "body": "## Why CLI\n\nModern CLI tools aren't just for purists anymore. With better TUI frameworks, fast Rust-based implementations, and AI integration, these tools genuinely outperform their GUI equivalents for daily developer workflows.\n\nEach tool below replaced something I used to open a browser or desktop app for. The common thread: they're all faster to invoke, easier to script, and work over SSH.\n\n## The List\n\n**lazygit** replaced GitHub Desktop and GitKraken. Full git workflow in the terminal — staging, committing, rebasing, conflict resolution — with a TUI that's faster than any GUI git client.\n\n**btop** replaced Activity Monitor / htop. Beautiful resource monitoring with mouse support, per-process GPU usage, and network stats. Looks better than most GUI system monitors.\n\n**jnv** replaced online JSON viewers. Interactive JSON navigator with jq filter preview. Paste any JSON and explore it with fuzzy search.\n\n**posting** replaced Postman. TUI HTTP client with collections, environment variables, and response formatting. Starts in milliseconds instead of Postman's 5-second load.\n\n**yazi** replaced Finder for file management. Terminal file manager with image preview, bulk rename, and plugin system. Integrates with fzf and zoxide for navigation.",
        "sources": [
          {
            "title": "GitHub - lazygit",
            "url": "https://github.com/jesseduffield/lazygit",
            "favicon": "https://github.com/favicon.ico"
          },
          {
            "title": "GitHub - btop",
            "url": "https://github.com/aristocratos/btop",
            "favicon": "https://github.com/favicon.ico"
          }
        ],
        "readingTime": 3
      },
      "tags": ["cli-tools", "developer-productivity", "open-source"],
      "importance": 2
    }
  ]
}
```

---

## ledger.json

Lives at the repo root. Tracks published post titles for deduplication.

### Fields

| Field | Type | Required |
|-------|------|----------|
| `entries` | array | ✅ |
| `lastUpdated` | string (ISO 8601) | ✅ |

Each entry: `{ "title": string, "date": "YYYY-MM-DD", "postId": string, "hash": string }`

The `hash` is a lowercase, punctuation-stripped version of the title for fuzzy matching.

### Example

```json
{
  "entries": [
    {
      "title": "Claude Opus 4: What Changes for Agent Builders",
      "date": "2026-03-19",
      "postId": "claude-opus-4-analysis",
      "hash": "claude opus 4 what changes for agent builders"
    },
    {
      "title": "Next.js 16 RC: Partial Prerendering Goes Stable",
      "date": "2026-03-19",
      "postId": "nextjs-16-features",
      "hash": "nextjs 16 rc partial prerendering goes stable"
    },
    {
      "title": "This Week in Startup Funding",
      "date": "2026-03-19",
      "postId": "startup-funding-roundup",
      "hash": "this week in startup funding"
    }
  ],
  "lastUpdated": "2026-03-19T08:45:00Z"
}
```

### Dedup Rules

- Prune entries older than 90 days on every update.
- Compare new titles against all entries using `scripts/check-dedup.py` (0.85 similarity threshold).
- If a match is found, rewrite the angle or drop the post.
