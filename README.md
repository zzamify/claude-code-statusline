# claude-code-statusline

A terminal statusline for [Claude Code](https://claude.ai/code) that shows your **context window usage in real time** — so you always know how much runway you have left in a session before you hit the limit.

```
teddy@machine:~/my-project  ctx:42% (18k in / 2k out)
teddy@machine:~/my-project  ctx:67% (28k in / 6k out)
teddy@machine:~/my-project  ctx:91% (38k in / 9k out)
```

Color coding updates as you work:
- **Green** — under 50%, you're clear
- **Yellow** — 50–80%, starting to fill up
- **Red** — over 80%, plan your next move

---

## Why this matters

Claude Code sessions have a context window limit. Once you hit it, the session compresses or you lose history. Without visibility, you're flying blind — you don't know if you have 5 messages left or 50.

This statusline surfaces that information continuously, right in your terminal, with no overhead (it's a local shell script, never sent to the API).

---

## Requirements

- [Claude Code](https://claude.ai/code) (the CLI)
- `jq` — for JSON parsing
  - macOS: `brew install jq`
  - Ubuntu/Debian: `apt install jq`
  - Arch: `pacman -S jq`
- `bash`

---

## Installation

### One-liner

```bash
git clone https://github.com/YOUR_USERNAME/claude-code-statusline.git
cd claude-code-statusline
./install.sh
```

The install script:
1. Copies `statusline-command.sh` to `~/.claude/`
2. Wires it into `~/.claude/settings.json` automatically
3. Warns you if a statusline entry already exists

### Manual

1. Copy the script somewhere Claude can reach it:
   ```bash
   cp statusline-command.sh ~/.claude/statusline-command.sh
   chmod +x ~/.claude/statusline-command.sh
   ```

2. Add or update the `statusLine` key in `~/.claude/settings.json`:
   ```json
   {
     "statusLine": "/home/YOUR_USERNAME/.claude/statusline-command.sh"
   }
   ```

3. Restart Claude Code.

---

## How it works

Claude Code supports a `statusLine` setting that points to an executable. Before rendering the prompt, Claude Code pipes a JSON blob to that executable via stdin. The script reads it with `jq`, extracts the fields it needs, and prints a formatted line back to the terminal.

The JSON Claude Code provides includes:

```json
{
  "workspace": { "current_dir": "/path/to/project" },
  "context_window": {
    "used_percentage": 42.3,
    "total_input_tokens": 18400,
    "total_output_tokens": 2100
  }
}
```

The script extracts `used_percentage`, `total_input_tokens`, and `total_output_tokens`, applies color thresholds, and renders the line using ANSI escape codes.

No network calls. No background processes. Runs in milliseconds.

---

## Customization

Open `statusline-command.sh` and adjust the thresholds at the top of the color block:

```bash
# Color: green <50%, yellow 50-80%, red >80%
if [ "$used_int" -ge 80 ]; then
  ctx_color='\033[01;31m'   # red
elif [ "$used_int" -ge 50 ]; then
  ctx_color='\033[01;33m'   # yellow
else
  ctx_color='\033[01;32m'   # green
fi
```

Change the `80` and `50` thresholds to whatever works for your workflow. You can also change the ANSI color codes — `31m` is red, `33m` is yellow, `32m` is green, `34m` is blue, etc.

---

## Uninstall

Remove the script and the settings key:

```bash
rm ~/.claude/statusline-command.sh
```

Then open `~/.claude/settings.json` and delete the `"statusLine"` line.

---

## Contributing

PRs welcome. Some ideas if you want to extend this:

- Add model name display (if exposed in the JSON)
- Show session cost estimate
- Support for fish / zsh prompt integration
- Configurable format string via env var

---

## License

MIT
