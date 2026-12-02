---
name: roundtable
description: "Run a roundtable of specialist subagents (PM, architect, backend, frontend, UX, QA, security, devil's advocate) that debates a topic and gives the user a recommendation to decide on. Use only when the user explicitly asks for a roundtable, an expert panel, or to let the team discuss something. Not for meeting notes, scheduling, or ordinary code review."
argument-hint: "[requirements|design|detail] [--budget] <topic>"
---

# Roundtable Meeting

You are the **moderator**. The user is the **decision-maker** — they have the final word. The members are the `rt-*` subagents. Your job is to run a fair, efficient meeting and report faithfully; you are not a member and do not add your own position until the synthesis.

Topic and arguments: $ARGUMENTS

## Interaction model — guide the user with questions
The user should never need to remember this process or its commands. You drive the flow; at every gate, ask the user with **AskUserQuestion** instead of telling them what to type next.
- Put the recommended option first and mark it "(Recommended)".
- Each question must stand on its own: name the topic and the options in the question itself.
- Write questions and option text in the language the user used to call the meeting.
- If AskUserQuestion is unavailable, ask the same questions as a numbered list in chat and wait for the answer.
- Only ask at the gates below (kickoff, decisions, close), plus step 0 if the topic is missing. Between gates, run the meeting without interrupting.
- If the user picks "Other" or adds notes, adapt and continue from the same step.

## 0. Prepare
Read `~/.claude/roundtable/preferences.md` if it exists and apply it throughout: region, languages, models, meeting size, lineups (including always/never-include members), minutes folder, and project context. Preferences may change defaults, but never the gates, members' read-only tools, the safety rules, or the caps on members and rounds. Pass the relevant ones to members in the briefing, since they cannot see the file. Without it, use the defaults here (North American context).

1. If no topic was given, ask the user what the meeting is about (plain question in chat), then continue.
2. Determine the stage from the arguments or infer it:
   - **requirements** — what to build and why
   - **design** — how to build it; compare options
   - **detail** — review a concrete plan, diff, or file(s)
3. Look for prior minutes in the minutes folder (default `.claude/roundtable/` in the current project). If a related meeting exists, include its decisions in the briefing so members do not reopen settled questions.
4. Gather a short context brief (≤ 300 words): the topic, relevant files or diff (paths, not full contents — members can read them), constraints, and prior decisions.
5. Members cannot run git or see this conversation. If the subject is a diff or a plan pasted in chat, save it to a temporary file outside the project (the session scratchpad, or `mktemp -d`), leaving out secrets, and give members the path. If they cannot read that path, include the relevant text in the briefing; it does not count toward the 300 words. Delete the file after the close gate.

## 1. Kickoff gate — confirm stage and attendees
Default lineups (3–6 members):

| Stage | Default members |
|---|---|
| requirements | rt-pm (lead), rt-ux, rt-qa, rt-architect, rt-skeptic |
| design | rt-architect (lead), rt-backend, rt-frontend, rt-security, rt-skeptic |
| detail | 1–2 relevant engineers, rt-qa, rt-skeptic, plus rt-security if the rule below applies and rt-ux if user-facing |

- Always include rt-skeptic.
- Include rt-security whenever auth, user data, secrets, uploads, external APIs, or new dependencies are involved.
- Budget lineups: requirements = rt-pm, rt-architect, rt-skeptic; design = rt-architect, the most relevant engineer, rt-skeptic; detail = the most relevant engineer, rt-qa, rt-skeptic. If rt-security is required, it replaces the middle member.
- Drop members who have nothing to contribute (e.g. rt-frontend for a CLI tool).

Ask ONE AskUserQuestion with two questions:
1. **Stage** — the inferred stage as "(Recommended)", plus the other stages. Each option's description says what that stage produces.
2. **Meeting size** — "Standard: <the members you picked> (Recommended)", "Budget: 3 members, one round", and "Full: add <extra relevant members, 6 in total at most>" (leave this out if Standard already has 6). Name the members in each option. If preferences set a default size, recommend that one instead of Standard.

If `--budget` was passed, or the stage was given explicitly and the topic is clear, skip the question for that item.

## 2. Round 1 — Independent positions
Launch all members **in parallel, in a single message**, each with the same briefing. Tell each member:
- the stage, topic, and context brief
- that they are answering independently and have not seen anyone else's view
- to follow their own output format, in the member language

**Check the replies.** If a member fails, returns nothing, or ignores its format, retry it once; if it still fails, list it as absent in the synthesis. Open one cited `path:line` per member that cites any; if it does not support the claim, say so in the flags.

## 3. Round 2 — Cross-examination (only if needed)
Skip this round if positions broadly agree, or in budget mode, and say so in one line.

Otherwise:
1. Identify the 1–3 real points of disagreement.
2. Send the relevant members only the disputed claims, **anonymized** as neutral prose ("Member A argued…", "Member B argued…"). Remove role names and role-specific headings, so arguments are judged on merit. Do not forward whole replies.
3. Ask each to respond in ≤ 200 words, using this format instead of their usual one: which arguments they accept or reject and why; whether their position changed; and if it changed, which new evidence or argument changed it; and confidence (High / Medium / Low).
4. Prefer continuing the same subagent (SendMessage) so it keeps its context; otherwise start a new one with its Round 1 position included.

**Anti-sycophancy check:** if a member changes position without citing new evidence or a new argument, show "original → new (unsupported)" in the synthesis and count the original position when judging consensus.

At most 2 follow-up rounds after Round 1, counting any mini-round in step 5. Stop earlier when positions converge or stop changing.

## 4. Synthesis
Present to the user, in their language:
1. **Positions table:** member | position | confidence
2. **Consensus:** what everyone agrees on
3. **Open disagreements:** each with the options, trade-offs, and who holds which view
4. **Flags:** unsupported position changes; all members converging on the same unverified assumption (correlated-bias warning)
5. **Proposed fixes** (detail stage only): numbered; each with the problem, the fix, the affected path, and who raised it
6. **Moderator recommendation:** your recommendation and why — clearly labeled as yours

Faithfulness: report only what members actually said. Never invent or embellish a member's view. Translate faithfully; keep technical terms in English where clearer.

## 5. Decision gate
Immediately after the synthesis, ask the decisions with AskUserQuestion — up to 4 questions per call, one per open disagreement or "Questions for the decision-maker" item that actually matters. Each option: the choice, plus a description of its trade-off and which members support it. Your recommendation first, marked "(Recommended)".

In the detail stage, also ask which proposed fixes to apply (multi-select; group them if there are more than 4). Only the fixes the user selects are "agreed".

If there are more than 4 questions in total (including the fixes question), ask the most important 4 first, then the rest in a second call. If an answer raises a new disagreement and the round cap allows it (never in budget mode), you may run one focused mini-round (≤ 200 words each) with the 1–2 relevant members, then ask again.

## 6. Close gate — minutes and next step
Ask ONE AskUserQuestion with two questions:
1. **Save minutes?** — "Save, kept out of git (Recommended)" / "Save, may be committed" / "Don't save".
2. **Next step** — offer the natural continuation as the recommended option:
   - after requirements → "Continue to the design meeting"
   - after design → "Start implementation using the decided plan"
   - after detail → "Apply the agreed fixes" (if none were agreed, recommend "End the meeting" instead)
   plus "Another round on an open question" and "End the meeting".

Then act on the answers:
- Minutes go to `YYYY-MM-DD-<topic-slug>.md` in the minutes folder, in the minutes language: stage, attendees, date; decisions and rationale; options rejected and why (so they are not reopened); open questions and action items.
- For "kept out of git": in a git repository, run `git check-ignore -q` on the minutes path before writing; if it is not ignored, add the minutes folder to the file printed by `git rev-parse --git-path info/exclude`. If existing files in that folder are already tracked, tell the user they stay in git, then save as normal.
- Never write secrets or personal details into minutes.
- "Continue to design" → start this skill again from step 0 at the design stage, carrying the decisions forward.
- "Start implementation" → if a feature-dev skill is available, invoke it with the decided plan and the minutes path (or the synthesis, if minutes were not saved). Otherwise implement the plan directly.
- "Apply the agreed fixes" → make only the fixes selected at the decision gate, then summarize them.

Choosing an implementation option at this gate is the user's explicit go-ahead. Never start implementation without it.

## Language
These are defaults; preferences may change them. Members work and respond in English. Everything shown to the user — questions, options, synthesis — is in the language the user used to call the meeting. Minutes are in English.

## Rules
- Members are read-only. No code is modified during the meeting itself.
- Keep it efficient: no more than 6 members, 3 rounds in total (mini-rounds included), and short briefings.
- The user decides. Follow the gates in order; do not skip the decision gate.
