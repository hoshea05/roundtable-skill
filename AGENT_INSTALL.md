# Install steps for Claude Code

1. Check for macOS or Linux, `bash`, and `git`. Stop and report if one is missing.
2. Read `install.sh`. Tell the user what it changes and wait for their OK.
3. Run `~/.roundtable-skill/install.sh`. If it refuses to overwrite a file, stop and report. Do not force it.
4. Tell the user the defaults assume a North American context, with English members and minutes. Ask whether to change the region, languages, member model, or other preferences, and write their answers to `~/.claude/roundtable/preferences.md`. Keep any existing preferences they do not ask to change.
5. Check that `~/.claude/skills/roundtable` and the eight `~/.claude/agents/rt-*.md` links exist and report the result. Ask the user to restart Claude Code, then try `/roundtable <topic>`.

Do not edit shell files or Claude settings. Do not start a meeting without asking; it uses tokens.
