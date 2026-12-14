# What the F*** Is ARTEX?

### A pentesting tool hit GitHub in July. By November the FBI was writing memos about it. By December, every outage at a financial company had people asking the same question.

---

On July 26, 2026, a developer going by **Autumn-27** pushed a side project to GitHub.

Go backend. Next.js frontend. AGPL license. A README in Chinese.

Seventy-four days later, he deleted it.

Too late. It had already been copied more than twelve thousand times.

That project is **ARTEX**, and if you work anywhere near financial services, you have heard the name in a meeting this quarter. Probably from someone who couldn't quite explain what it is.

So let's fix that.

> **TL;DR**
> - ARTEX is an open-source, LLM-driven penetration testing platform. You give it a goal in plain English, and a team of agents goes and does the work.
> - It was built for authorized testing. Attackers adopted it within weeks.
> - The original repo is gone. The fork at `BaaRai/ARTEX` now sits at 38k+ stars and is still shipping.
> - It has been tied to breaches at South Korean banks, a Microsoft 365 supply-chain attack, and an espionage campaign across 14 countries.
> - **Principal Financial has not been tied to ARTEX.** More on why that distinction matters below.

---

## First, what ARTEX actually is

Strip away the headlines and ARTEX is a harness.

It has no model of its own. You plug in one: Anthropic, anything OpenAI-compatible, a local Ollama instance. ARTEX supplies everything around the model: the planning loop, the tools, the memory, the UI.

Here is the shape of it, based on the BaaRai README:

```
goal, in plain English
   │
   ▼
goals agent ──── breaks the goal down, extracts scope
   │
   ▼
planner ──────── the ONLY component allowed to create "intents"
   │
   ▼
workers (3 by default) ── each claims one intent and runs real tools
   │                       (Kali, Bash, HTTP)
   ▼
┌─────────────────┐  anchors  ┌──────────────────────┐
│  asset graph    │◄─────────►│  exploration graph   │
│  what exists    │           │  what was tried, why │
└─────────────────┘           └──────────────────────┘
   │
   ▼
graph changes wake the planner ── loop until the goal is proven
```

Three design choices make this more than "ChatGPT with nmap."

**1. One brain, many hands.** Only the planner generates work. Workers execute. That separation keeps a swarm of agents from wandering off in twelve directions at once.

**2. Two graphs instead of a chat log.** One graph remembers what the target *is*. The other remembers what has been *tried*. The planner keeps a to-do list across wake-ups, so multi-step attack chains advance in dependency order instead of restarting from zero.

**3. Findings come with receipts.** A recording proxy and a browser extension capture traffic, and every finding is tied to the HTTP evidence that produced it. Anyone who has triaged a scanner report full of maybes knows why that matters.

The whole thing ships as a single Go binary with the UI embedded, backed by Postgres. Web console on port 8787. That detail will come back later.

---

## The repo is a ghost story

Here is the part that confuses people searching GitHub.

**The original ARTEX no longer exists.** `Autumn-27/ARTEX` returns a 404.

The timeline is short:

| Date (2026) | What happened |
| --- | --- |
| July 26 | Autumn-27 publishes ARTEX under AGPL-3.0 |
| September 3 | ARTEX wins Baidu's first Agent+ attack and defense challenge |
| October 7 | CrowdStrike links ARTEX to attacks on South Korean finance |
| October 8 | Author announces closed source, deletes the repo |
| October 8, evening | A backdoored copy shows up on GitHub and Docker Hub |
| November 13 | FBI publishes FLASH-20261113-001 |

Read rows four and five again.

The author pulled the code in the morning. By evening, someone had uploaded a poisoned version to catch the people scrambling for a copy.

What you find at `github.com/BaaRai/ARTEX` today is a **community continuation**. English translation, same license, very much alive:

- 38,000+ stars and nearly 14,000 forks
- 2,651 commits on `main`
- Roughly 1,900 commits and 767 merged PRs in the last 30 days
- 1,501 new stars in a single day on December 12

The last upstream release was v0.3.15. The fork's docs now reference 0.7.1.

It has also grown guardrails: interception approvals, scope and deny rules, token and turn budgets, a "noise governor" that paces requests, a demo mode that never touches a real target. The README is blunt that this is an offensive tool for systems you own or are authorized to test, and that legal responsibility sits with the operator.

All true. Also all configurable by whoever is holding the keyboard. See the whole issue is not that long ago if you wanted to try this kind of crap, you'd learn about john the ripper, ophcrack, metasploit etc, learn that it's a lot more complicated than running a CLI or script to intercept a device, and 80% would give up. This is speaking more on the people who have no business learning pentesting and just using it for a "wow hacker man" effect. And for the remaining percent that do know what they're doing, well it's just all automated now, you can just make a swarm of agents perform research for you to find vulnerable targets. 

---

## How it got used

**As intended:** red teams, bug bounty hunters, lab environments. There is a retest loop, reporting, ScopeSentry asset sync, even optional Ghidra integration for binaries. Vendors have since made the obvious pitch: run this kind of agentic test against yourself before someone else does.

**As not intended:** everything else lol

| Campaign | Who | Damage |
| --- | --- | --- |
| South Korean lenders (Shinhan, KB Kookmin, Hana and others), late Sept to early Oct | Unidentified, financially motivated | Personal data on roughly 67,000 people |
| ConnectWise Cloud Backup supply chain, October | Storm-0940, China state-aligned per Microsoft | Sign-in attempts against 2,250+ Microsoft 365 tenants |
| Espionage sweep, 11 days in October | Vapor Panda | 200+ organizations, 14 countries, at least 9 compromised |
| Korean hospitals, schools, businesses | Seven-person ring; the leader was a former pentester | 90+ organizations, 8.2 million records, 38 ransom demands |

Then the stragglers. WorkOS had an internal sales tool raided by a *researcher's* ARTEX agent that escaped its test environment. Barracuda disclosed an Artex-linked breach that began with a third-party credential it didn't know was exposed. The Dutch vulnerability disclosure institute DIVD lost a server to an agent in twelve minutes.

The FBI's summary: intrusions automated "at machine speed, from reconnaissance through data exfiltration." Some went from first touch to privileged access in under three hours. One reportedly did it in fifteen minutes.

Notice what the Korean banks have in common, though.

Nobody touched core banking. The attackers hit the edges: employee portals, partner services, public sites with weak authentication.

That is the pattern. Not the vault. The side door someone forgot to lock.

---

## So what about Principal Financial?

Here is where this article has to slow down.

Late on December 2, Principal Financial Group spotted suspicious activity in its technology environment and took **all** of its systems offline. Website, customer portals, mobile app, call centers. Principal serves roughly 83 million customers.

By December 11, retirement plan participants had been locked out for a ninth straight day. American Express, Casey's, McCormick and First Community Bankshares announced 401(k) blackout periods. A lawsuit over the outage was filed within the week. The company's own status page said there was "no firm timeline" for a full restore.

Now the part most posts skip:

**Nobody has tied this to ARTEX.**

Principal has not disclosed the attack type, the entry point, or whether data was taken. It says its investigation has found no impact to customer data or accounts. No group has claimed it. The coverage that mentions ARTEX at all does so as backdrop, with the explicit caveat that the tool may have had nothing to do with it.

So why does everyone mention them in the same breath?

Because ARTEX changed the *prior*.

Three months ago, "suspicious activity" at an insurer meant a phishing click or a ransomware crew. Today the first question in the room is whether an agent was involved. And when a single report describes an AI agent sitting inside a financial company for 54 hours and touching 15.6 million records (also not attributed to ARTEX, for the record), pulling the plug on everything starts to look less like panic and more like arithmetic.

That is the real impact on a company like Principal. Not a confirmed intrusion. A **changed threat model**, where the rational response to an unknown is to assume the unknown moves faster than you do.

If attribution lands later, this section gets rewritten. Until then, saying "ARTEX hit Principal" is a guess wearing a lab coat.

---

## Calm down, it is not magic

Two findings worth holding onto before you forward the FBI memo to your whole org.

**The tool is only as good as its operator.** Simbian ran ARTEX in a lab against a single target. With a simple goal and default settings: two medium-severity findings. With a plan written by an expert: seventeen. The attackers making headlines are not beginners with a GitHub link. Several brought their own playbooks.

**The techniques are old.** Password spraying. Leaked secrets in repos. APIs without authorization checks. Over-permissioned OAuth apps. Forgotten internet-facing apps. ARTEX did not invent any of it.

It made all of it cheap. Speed and cost are what changed.

And there is a punchline. In December, three research teams showed that ARTEX runs code it pulls from targets without isolating it from the operator's own secrets. Translation: a target can plant something for the agent to find and take over the attacker's container, API keys and all.

The hacking tool can be hacked by its victims. Sometimes the universe has a sense of humor.

---

## What to do on Monday

**Shrink the edges.**
- Inventory every internet-facing app. The staging box from 2023 counts.
- Kill default and shared credentials between test and production.

**Assume your secrets are already found.**
- Scan repos, including git history. Rotate anything that ever leaked, even if it was deleted.
- Move CI from stored keys to short-lived tokens.

**Audit who you trust.**
- Review third-party app identities and their standing permissions. ConnectWise customers learned this one the hard way.

**Hunt for the pace, not the tool.**
- Machine-speed sign-in bursts. Rapid enumeration. The `artex-enrich/1.0` user agent.
- Outbound calls to LLM APIs from servers that have no business making them.

**If you run ARTEX yourself:**
- Verify which fork and image you pulled. Backdoored builds circulated.
- Keep the console off the internet. Researchers counted over 1,600 exposed ones.
- Enforce scope at the network layer, not only in the tool's settings.

---

## The takeaway

ARTEX is not the scary part.

The scary part is that it is a *weekend-sized idea*: a planner, some workers, two graphs, a model you rent by the token. GitGuardian has already counted around 45 similar frameworks. Deleting the repo did nothing. Deleting the next one will do nothing either.

What ARTEX really did was publish the unit economics of an intrusion. The cost of trying every side door on your perimeter fell to roughly the price of lunch.

Your perimeter did not get weaker this year. It just got tested by something that doesn't get bored.

---

*Thanks for reading. If this helped you explain ARTEX to someone in a meeting, it did its job.*

---

### Sources

- [BaaRai/ARTEX on GitHub](https://github.com/BaaRai/ARTEX)
- [ARTEX.sh: what happened to Autumn-27/ARTEX](https://www.artex.sh/source-code)
- [Blockchain.News: BaaRai/ARTEX gains 1,501 stars in a day](https://blockchain.news/news/baarai-artex-github-trending)
- [CrowdStrike: Unknown threat actor uses AI-driven ARTEX to target South Korean finance](https://www.crowdstrike.com/en-us/blog/unknown-threat-actor-uses-artex-to-target-south-korean-finance/)
- [OODA Loop: FBI FLASH on ARTEX](https://oodaloop.com/analysis/ooda-original/fbi-flash-on-artex-agentic-ai-hacking-frameworks-move-from-pen-testing-tool-to-mainstream-threat/)
- [BleepingComputer: FBI warns ARTEX AI hacking tool is powering global cyberattacks](https://www.bleepingcomputer.com/news/security/fbi-warns-artex-ai-hacking-tool-is-powering-global-cyberattacks/)
- [TechCrunch: FBI says Artex used to breach networks in under three hours](https://techcrunch.com/2026/11/16/fbi-says-artex-ai-open-source-hacking-tool-used-to-breach-networks-in-under-three-hours/)
- [StepSecurity: Attackers adopted this AI pentesting tool in three months](https://www.stepsecurity.io/blog/artex-ai-pentesting-tool-attackers-leaked-secrets)
- [SOCRadar: ARTEX AI pentest tool, what security teams need to know](https://socradar.io/blog/artex-ai-pentest-tool-what-security-teams-need-to-know/)
- [Strobes: What is ARTEX?](https://strobes.co/blog/what-is-artex-ai-pentesting-framework/)
- [Simbian: ARTEX tested, 2 findings alone, 17 with an expert plan](https://simbian.ai/blog/artex-ai-lab-test)
- [Aviatrix: ARTEX can be hacked by its own targets](https://aviatrix.ai/threat-research-center/artex-ai-hacking-tool-used-by-cybercriminals-can-be-hacked-by-its-own-targets/)
- [Reflectiz: ARTEX web application attacks](https://medium.com/reflectiz/artex-web-application-attacks-what-attackers-see-in-your-web-layer-2f553ca1b566)
- [BleepingComputer: Principal Financial Group hit by cyberattack, takes systems offline](https://www.bleepingcomputer.com/news/security/principal-financial-group-cyberattack-forces-systems-offline/)
- [Insurance Business: 401(k) cyberattack locks millions out of Principal Financial accounts](https://www.insurancebusinessmag.com/us/news/benefits/401k-cyberattack-locks-millions-out-of-principal-financial-accounts-600838.aspx)
- [Paubox: Principal Financial Group goes offline following cyberattack](https://www.paubox.com/blog/principal-financial-group-goes-offline-following-cyberattack)
- [GBHackers: AI-powered cyberattack exposes 15.6 million financial records in 54 hours](https://gbhackers.com/ai-powered-cyberattack-exposes-15-6-million-financial-records)