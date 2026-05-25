# Lucide React Icons Skill

A skill for AI coding assistants (Claude Code, Codex, etc.) that streamlines
adding [Lucide React](https://lucide.dev/) icons to your React projects.

## What it does

When you tell your AI assistant you need an icon, this skill:

1. Launches a local icon browser at `http://localhost:5173`
2. You search/browse 1500+ icons and click to copy a name
3. You paste the name back to the AI with where you want it
4. The AI generates code following Lucide React best practices

## Features

- 🔍 **Full-text search** — name + tags (e.g. "delete" finds Trash, Trash2)
- 🏷️ **Category filter** — navigation, files, social, etc.
- ⭐ **Favorites** — pin icons you use often (saved in localStorage)
- 🕐 **Recently used** — last 24 icons auto-tracked
- ⌨️ **Keyboard shortcuts** — `/` or `⌘K` to focus search, `Esc` to close
- 🌓 **Auto dark mode** — follows your system preference
- 📋 **One-click copy** — click any icon to copy its PascalCase name
- 🚀 **Zero install** — single HTML file + `npx serve`, no `node_modules`

- **Project icon scanning** - see which `lucide-react` icons are already used by file

## Setup

### Prerequisites

- Node.js ≥ 14 (for `npx`)
- An AI coding assistant that supports Skills (Claude Code, Codex, etc.)
- A modern browser (Chrome, Firefox, Safari, Edge)

### Installation

1. Drop this `lucide-react-skill/` folder into your assistant's skills directory.
2. Make scripts executable (one-time):
   ```bash
   chmod +x scripts/start.sh scripts/stop.sh
   ```
3. Done. The assistant will discover the skill via `SKILL.md`.

### Manual usage (without an AI assistant)

You can also use the icon browser standalone:

```bash
bash scripts/start.sh
# Opens http://localhost:5173 in your browser

bash scripts/stop.sh
# Stops the server
```

Run the start script from the project root you want to scan:

```bash
bash /path/to/lucide-react-skill/scripts/start.sh
```

## How to use with an AI assistant

Just ask naturally:

> "I need a delete icon for the user table"

The assistant will start the icon browser, you'll pick `Trash2`, paste it back:

> "Trash2 — in the actions column of each row"

The assistant generates:

```jsx
import { Trash2 } from 'lucide-react';

<button aria-label="Delete user" className="p-1.5 rounded hover:bg-gray-100 text-gray-500 hover:text-red-600">
  <Trash2 className="size-4" />
</button>
```

## Project icon scanning

When the skill starts, it scans the current working directory for
`lucide-react` named imports in `.tsx`, `.ts`, `.jsx`, `.js`, and `.mjs`
files. The browser shows the results in the **Used in project** tab, grouped
by file.

The scan writes two identical JSON files:

- `<project>/.lucide-icons.json` is the authoritative project copy. It is
  useful for AI assistants and teammates, so do not add it to the project
  `.gitignore`; commit it if your team wants shared icon usage context.
- `viewer/current-project-icons.json` is a browser-only copy generated inside
  this skill. It is ignored by this skill's `.gitignore`.

The AI assistant can read `.lucide-icons.json` to recommend icons that already
match the project, avoid duplicate semantic choices, and estimate refactoring
impact when icon usage changes.

To manually regenerate scan data:

```bash
node scripts/scan-project.mjs /path/to/project
```

Warnings in the JSON mean the scanner found a pattern that regular expression
analysis cannot fully resolve, such as `import * as Icons from 'lucide-react'`
or `import('lucide-react')`. The scan still succeeds; those files may need
manual review.

## File structure

```
lucide-react-skill/
├── SKILL.md                       # Skill definition for the AI
├── README.md                      # This file
├── viewer/
│   └── index.html                 # The icon browser UI (self-contained)
├── scripts/
│   ├── start.sh                   # Start local server
│   └── stop.sh                    # Stop local server
└── examples/
    ├── best-practices.md          # Quick reference for the AI
    └── common-patterns.md         # Copy-pasteable component recipes
```

## Configuration

### Change the port

Edit `scripts/start.sh`:

```bash
PORT=5173  # Change to any free port
```

### Customize best practices

Edit `SKILL.md` — the "Best practices" section is what guides the AI.
For example, if your project uses `clsx` instead of `cn`, or doesn't use
Tailwind, update the relevant examples there.

## Privacy & network

- The icon browser loads `lucide` and metadata from public CDNs
  (`esm.sh`, `unpkg.com`) on first load. Subsequent loads use the browser cache.
- Favorites and recently used icons are stored in **localStorage only** —
  no server, no tracking.
- The local server (`npx serve`) is bound to localhost only.

## Troubleshooting

**Port 5173 in use:** Edit `PORT` in `scripts/start.sh`.

**Server won't start:** Verify Node.js is installed (`node --version`).

**No icons loading:** Check your internet connection. The CDNs need to be
reachable on first load.

**Some icons missing:** Your project's `lucide-react` version might be
older than the CDN's latest. Run `npm update lucide-react`.

**Want to update icon library:** It auto-updates from CDN on each load.
Nothing to do.

## License

This project is released under [The Unlicense](LICENSE). Use, modify,
and distribute freely.

Lucide icons themselves are ISC-licensed.
See [lucide.dev](https://lucide.dev/) for details.
