# Command Post — Lessons Learned (AAR Log)

Append-only. One line per lesson:
`- [YYYY-MM-DD] [domain] What happened, one sentence. RULE: standing rule going forward, one sentence.`
Domains: delegation | verification | facts | tooling | planning | user-pref
When a lesson recurs three times, promote it into commander-doctrine.md and note the promotion here.

## Lessons

- [2026-07-06] [facts] Product claims from training data (model lineups, tool schemas) were stale against live docs during skill builds. RULE: verify any Anthropic product, API, or config-format claim against current official docs before it goes into a deliverable.
- [2026-07-06] [tooling] Pinned model IDs in agent configs would have broken on the next model generation. RULE: use model aliases (opus, sonnet, haiku) in agent definitions so the stack upgrades itself.
- [2026-07-06] [verification] Deliverables built for real-world use (resumes, claims documents) repeatedly accumulated small fact drift across iterations. RULE: load-bearing facts ship only after an adversarial verification pass against a canonical facts source; a single secondary source never confirms a superlative.
- [2026-07-06] [delegation] Multi-agent runs cost multiples of a single thread; agent count is not thoroughness. RULE: every spawned agent needs a job the commander genuinely should not do in the main thread, and deploying nothing is a valid decision.
