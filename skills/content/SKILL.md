---
name: content
description: Draft and tighten technical social posts (LinkedIn, release notes, short engineering write-ups) in Max's plain-English engineering voice, free of LLM marketing slop and implementation-detail overload. Use when the user runs /content or asks to write or tighten a social post, launch post, or technical announcement.
argument-hint: "[topic, release, or draft]"
---

# Content

Turn real engineering work into a tight, human-sounding technical post (LinkedIn, release announcement, or short engineering write-up) without slipping into LinkedIn-slop or raw implementation trivia. Pairs with `/graphic` when the post needs an accompanying visual.

Never commit, push, or modify repo code. Output the draft directly in chat unless the user asks for a file under `<main checkout>/.plans/`.

## Workflow

1. **Ground the facts first.** Before drafting, verify any version, count, URL, package name, or claim directly against the repo (`git log`, package manifest, test run, docs URL). Never fabricate numbers or claim unchecked progress.
2. **Find the single thesis.** Identify the one real engineering or epistemic takeaway worth reading (what you actually learned, why the problem is hard, or what changed how you worked) — not a feature list or a diary of every PR.
3. **Draft at the systems-and-concepts altitude.** Write one crisp draft (typically 150–260 words for LinkedIn) following the shape and voice rules below.
4. **Self-audit for LLM-isms before replying.** Strip every banned phrasing, rhetorical contrast, and filler sentence before showing the draft. If you catch yourself narrating *why* the process was clever, cut the narration and let the steps speak.
5. **Iterate tightly.** When the user pushes back on a line or tone, fix the root cadence rather than swapping synonyms.

## Shape

Top to bottom. Drop any slot that has nothing real to say:

1. **Opener (1 line):** What shipped or what happened, plainly. No throat-clearing.
2. **What it replaces (1–2 lines):** What the tool is and what ugly alternative it replaces (e.g., *"Instead of maintaining a folder of nightly cleanup scripts or bolting on a heavy compliance platform..."*).
3. **The real problem (2–3 lines):** Why the usual approach fails — concrete, honest, no melodrama.
4. **What you actually did (3–5 short bullets):** Concrete steps the reader can picture. Show, don't tell.
5. **The punchline (2–3 lines):** Land the thesis cleanly — why the approach actually matters once you've done it.
6. **Close + links (1 line + bare URLs):** Bring it back to the release honestly (RC vs GA, what's next) and list docs, repo, and package links on separate lines.

## Voice & Anti-Slop Rules

- **Sound like a senior engineer talking to peers, not a copywriter.** Plain British English, short declarative sentences, Oxford comma everywhere.
- **Avoid the two LLM failure poles:**
  - *Pole 1 — LinkedIn/marketing slop:* Never use `"The honest story:"`, `"It wasn't X — it was Y"`, `"Here's why:"`, `"make that harder, not easier"`, `"order of operations"`, `"gave us the nerve to"`, `"the worst place to fool yourself"`, bold-lead slogan bullets, hype adjectives (`powerful`, `seamless`, `blazing`, `robust`, `game-changer`), or salesy CTAs (`"If you're on X, take a look!"`).
  - *Pole 2 — Internals overload & stat-flexing:* Don't dump low-level SQL, internal class names, or giant test-count flexes (`507-case matrix`, `9,100 tests`) that read like "number goes big". Speak in systems and concepts (*"each row a plain given/when/then checked by independent SQL queries against real Postgres"*).
- **Translate house jargon for outsiders.** Never drop internal words (`unslop`, `slop-hunt`, `shortfall`, `oracle`) without either introducing them concretely on first use or replacing them with plain English (*"periodic cold-read reviews focused purely on removing unearned complexity"*).
- **Show, don't narrate.** Don't spend a paragraph explaining how the workflow works before listing the workflow — let the bullets carry it.
- **Honest status.** If it's an RC, say it's staying an RC until it has real production mileage. Never oversell unverified maturity.

## Hashtags (when asked for LinkedIn tags)

- 4–5 tags max; never hashtag soup.
- Cover **both** audiences the post actually speaks to: 2–3 concrete stack/domain tags (e.g., `#dotnet #postgresql #dataprivacy #gdpr`) plus 1–2 tags for the engineering thesis (e.g., `#aicoding` or `#softwaretesting`).
- Skip generic fluff (`#softwareengineering`, `#opensource`, `#programming`, `#tech`) and skip overly narrow sub-library tags unless the post is specifically about that sub-library.
