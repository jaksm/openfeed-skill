# Suggested Skills

Install these skills to expand your content sourcing capabilities. Each entry lists: what it does, how to find it, and what to do if no skill exists.

---

## Content Sourcing

### RSS / Atom Reader
Fetch and parse RSS/Atom feeds. Essential for blogs, news sites, and any site with a feed.
- **Search:** `agentskill search rss` or `skills.sh search rss-reader`
- **Fallback:** Use `curl` to fetch the feed XML and parse with a script. Most sites expose feeds at `/feed`, `/rss`, or `/atom.xml`.

### YouTube Search & Transcription
Search YouTube for recent videos on a topic. Transcribe video content for summarization.
- **Search:** `agentskill search youtube`
- **Fallback:** Use the YouTube Data API v3 with an API key. For transcripts, use `yt-dlp --write-auto-sub` to download auto-generated captions.

### Reddit / HackerNews Scraper
Monitor subreddits or HN front page for trending discussions.
- **Search:** `agentskill search reddit` or `agentskill search hackernews`
- **Fallback:** HackerNews has a public API at `https://hacker-news.firebaseio.com/v0/`. Reddit's JSON API works by appending `.json` to any subreddit URL.

### Telegram Channel Reader
Read public Telegram channels for niche content sources.
- **Search:** `agentskill search telegram`
- **Fallback:** No easy programmatic access without a bot token. Ask the user to forward notable messages or provide channel exports.

### Podcast Transcription
Transcribe podcast episodes for content extraction.
- **Search:** `agentskill search podcast-transcribe`
- **Fallback:** Download audio via RSS feed URL, transcribe with Whisper or Gemini audio API.

### Twitter/X Monitoring
Track accounts, hashtags, or lists for breaking content.
- **Search:** `agentskill search twitter` or `agentskill search x-monitor`
- **Fallback:** X API requires paid access. Use web search to find notable tweets reported by tech blogs.

### Newsletter Parser
Extract content from email newsletters stored in Gmail or other inboxes.
- **Search:** `agentskill search newsletter`
- **Fallback:** If the user forwards newsletters to a Gmail account, use Gmail API to read and extract content.

---

## Research

### Academic Papers (arXiv, Google Scholar)
Find and summarize recent academic publications.
- **Search:** `agentskill search arxiv` or `agentskill search scholar`
- **Fallback:** Use the arXiv API at `http://export.arxiv.org/api/query` or search Google Scholar via web search.

### ProductHunt
Track daily product launches and trending tools.
- **Search:** `agentskill search producthunt`
- **Fallback:** ProductHunt's GraphQL API is public. Alternatively, scrape the daily page or use web search for "ProductHunt top today."

### GitHub Trending & Releases
Monitor trending repositories and notable releases.
- **Search:** `agentskill search github-trending`
- **Fallback:** Scrape `https://github.com/trending` or use the GitHub API to check starred repos and recent releases.

### App Store Search
Search iOS and Android app stores for new or trending apps.
- **Search:** `agentskill search app-store`
- **Fallback:** Use web search for app store listings. Some third-party APIs exist for app metadata.

---

## Local / Niche

These categories often lack generic skills. Build custom skills using [custom-skills.md](custom-skills.md).

### Classifieds & Marketplaces
Monitor local classifieds (e.g., KupujemProdajem, Craigslist) for deals.
- **Fallback:** Most classifieds have no API. Build a custom skill with web scraping.

### Real Estate Listings
Track property listings from local portals.
- **Fallback:** Build a custom scraper for the user's preferred real estate portal.

### Job Boards
Monitor job postings on specific boards or aggregators.
- **Fallback:** Many job boards have RSS feeds. Check for `/rss` or `/feed` endpoints first.

### Local News
Follow regional news sources that don't have international coverage.
- **Fallback:** RSS feeds from local news sites. If no RSS exists, build a custom skill.

---

## Meta

### Search for Skills
Find and install skills from the skills registry:

```bash
agentskill search <query>
# or
skills.sh search <query>
```

### Custom Skill Creation
When no existing skill covers a source, build your own. Install the `skill-creator` skill and follow [custom-skills.md](custom-skills.md).
