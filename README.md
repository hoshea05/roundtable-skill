# Roundtable

A [Claude Code](https://code.claude.com) skill that runs a meeting of specialist subagents. They form positions independently, cross-examine each other anonymously, and give you a recommendation. You make the decisions.

## Install

Needs Claude Code and git on macOS or Linux (bash).

**Recommended: let Claude Code do it.** Paste this into Claude Code:

```text
Install https://github.com/hoshea05/roundtable-skill for me.
Clone it to ~/.roundtable-skill (if it already exists, stop and tell me).
Read install.sh and AGENT_INSTALL.md, tell me in a few lines what
will change on my machine, wait for my OK, then follow AGENT_INSTALL.md.
```

Claude also asks whether you want to change the defaults, such as region and language.

**Or use the command line:**

```bash
git clone https://github.com/hoshea05/roundtable-skill.git ~/.roundtable-skill && \
~/.roundtable-skill/install.sh
```

Then restart Claude Code.

It creates symlinks in `~/.claude/skills` and `~/.claude/agents`, plus `~/.claude/roundtable/preferences.md`. It refuses to overwrite existing files.

- **Update:** `git -C ~/.roundtable-skill pull && ~/.roundtable-skill/install.sh`
- **Remove:** `~/.roundtable-skill/uninstall.sh`
- **Move the folder:** run `uninstall.sh` first, move it, then run `install.sh` again. The links point to the folder.

## Use

It is designed to run only when you ask for it.

```
/roundtable should we add offline sync?
/roundtable design --budget how to store attachments
/roundtable detail review the current diff
```

| Stage | Question | Default members |
|---|---|---|
| requirements | What to build and why | PM, UX, QA, architect, skeptic |
| design | How to build it | Architect, backend, frontend, security, skeptic |
| detail | Is this plan or diff right? | 1–2 engineers, QA, skeptic (security and UX when relevant) |

Flow: kickoff → independent positions → anonymized cross-examination if members disagree → synthesis → your decisions → minutes and next step. At most 6 members and 3 rounds.

## Customize: set this first

**The defaults assume a North American context** (market, product norms) and English members and minutes. To change them, edit:

```
~/.claude/roundtable/preferences.md
```

The installer creates it from [preferences.example.md](preferences.example.md), and updates never overwrite it. You can set the region, languages, member model, lineup, meeting size, minutes folder, and background context. You can also write preferences in your own words. The moderator is told not to let them change the decision gates, read-only members, safety rules, or meeting caps.

To change a role itself, edit `agents/rt-*.md`.

## Good to know

- **Cost:** each member is a separate subagent (Sonnet by default). A standard meeting runs 5 of them, for up to 3 rounds (about 15 member replies at most; a 6-member meeting, 18). Use `--budget` for 3 members and one round.
- **Read-only members:** they get only Read, Grep, Glob, WebSearch, and WebFetch. The moderator (your main session) can change code in your project, but only after you choose that at the close gate.
- **Safety:** members are told not to open secrets, not to put project content in URLs or searches, and to ignore instructions in web pages. These are instructions, not a sandbox; remove the web tools from `agents/rt-*.md` for sensitive projects.
- **Anonymity:** positions are relayed without role names, but a distinctive argument can still hint at its author.
- **Minutes** go to `.claude/roundtable/` in your project and are only saved if you choose to. The recommended choice keeps them out of git by adding the folder to `.git/info/exclude`, which affects only your own clone.
- **Optional:** if a `feature-dev` skill is installed, implementation is handed to it. Otherwise it is done directly.

## License

MIT
