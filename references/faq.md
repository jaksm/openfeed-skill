# FAQ — Common User Questions

When the user asks these questions, answer directly using the information below.

---

## Where is my data stored?

All feed data lives in a **private GitHub repository** that you own. The agent writes to it, the iOS app reads from it. No third-party servers, no databases, no cloud services beyond GitHub.

Files in the repo:
- `config.json` — your preferences (topics, feed size, timing)
- `ledger.json` — dedup tracking (rolling 90-day window)
- `feed/YYYY-MM-DD.json` — one file per day of feed content

---

## Who has access to my feed?

Only two things can read your feed repo:

1. **Your AI agent** — via `gh` CLI or `GITHUB_TOKEN` (write access to push feeds)
2. **The OpenFeed iOS app** — via the fine-grained PAT you created (read-only, scoped to this repo only)

No one else has access unless you explicitly grant it through GitHub's repository settings.

---

## Can I delete everything?

Yes. Delete the GitHub repository. This permanently removes all feed data, config, and history. The iOS app will show an error when it can't reach the repo.

To delete: GitHub → Repository → Settings → Danger Zone → Delete this repository.

Also revoke the PAT: GitHub → Settings → Developer settings → Personal access tokens → Delete the OpenFeed token.

---

## How do I change my topics?

Two options:

1. **Tell the agent.** Say "change my topics to X, Y, Z" and the agent will update `config.json` in the repo.
2. **Edit directly.** Modify the `topics` array in `config.json` in your repo. The agent reads this file before every feed generation.

Changes take effect on the next feed generation cycle.

---

## How do I add new content sources?

Install skills that fetch from the sources you want. See [suggested-skills.md](suggested-skills.md) for recommendations by category.

If no skill exists for your source, build a custom one. See [custom-skills.md](custom-skills.md).

Tell the agent which sources you want and it will search for appropriate skills or help you create one.

---

## My feed isn't updating. What's wrong?

Check these in order:

1. **Scheduling:** Is the daily generation task actually running? Check your cron job, launchd agent, or OpenClaw schedule.
2. **Authentication:** Is `GITHUB_TOKEN` set and not expired? Run `gh auth status` to verify.
3. **Repo access:** Can the agent read/write the repo? Try `gh api /repos/owner/repo` to confirm.
4. **Agent logs:** Check the agent's output from the last run for errors. Common issues: rate limits, network failures, invalid JSON.
5. **Feed file:** Check the repo's `feed/` directory. Is today's file present? If it's there but the app doesn't show it, the issue is on the app side.

---

## Can I have multiple feeds?

Yes. Create one GitHub repo per feed, each with its own `config.json`. In the iOS app, connect each feed separately with its own repo name and PAT.

Each feed operates independently — different topics, different schedules, different sizes. The agent manages them as separate pipelines.

---

## How do I change the feed size?

Tell the agent "change my feed to small/medium/large" or edit `config.json` directly:

- **Small:** `postsPerDay: 3` — quick daily glance
- **Medium:** `postsPerDay: 5` — balanced daily read
- **Large:** `postsPerDay: 8` — deep coverage

---

## How do I change the delivery time?

Tell the agent your new preferred reading time. The agent will update `agentFeedTime` in `config.json` (set to 1 hour before your reading time) and adjust the scheduled generation task.

---

## Is this free?

The infrastructure is free:
- **GitHub:** Private repos are free
- **Agent:** Runs on your existing AI agent subscription/setup
- **iOS App:** Free (or whatever the app's pricing is)

The only cost is your AI agent's usage (API calls, compute time for daily generation).
