---
name: lucide-react-icons
description: |
  Helps the user add Lucide React icons to their project. Run this skill whenever
  the user expresses intent to add, find, or use an icon (phrases like "add an
  icon", "I need a delete icon", "what icon should I use for X", "give me an
  icon for Y"). Running the skill launches a local browser-based icon picker;
  the user selects an icon visually and pastes its PascalCase name back into
  chat, then you generate React code following Lucide best practices.
---

# Lucide React Icon Skill

## What this skill does

This skill helps the user pick and use Lucide React icons by:

1. **Launching a local icon browser** at `http://localhost:5173` where the user
   can search, filter, and click icons to copy their PascalCase names.
2. **Providing Lucide React best practices** so the code you generate is
   idiomatic, performant, and consistent with modern React + Tailwind projects.
3. **Establishing a focused conversation mode** where the user picks an icon
   visually and tells you where to use it; you handle the code generation.

## When to invoke this skill

Invoke automatically when the user mentions needing an icon:

- "I need a [delete / settings / search / ...] icon"
- "Add an icon for [feature]"
- "What icon should I use for X?"
- "Give me an icon to represent Y"
- "Find an icon for Z"
- "Help me pick an icon"

Also invoke when the user explicitly asks to use this skill.

## Workflow

### Step 1: Launch the icon browser

Run this command to start the local server:

```bash
bash scripts/start.sh
```

The script will:
- Scan the current working directory for `lucide-react` icon usage and write
  `<project>/.lucide-icons.json` plus `viewer/current-project-icons.json`
- Start `npx serve` on port 5173 (no npm install needed; no `node_modules` created)
- Wait until the server is ready
- Open the browser automatically (macOS / Linux / Windows)
- Print the URL

If the user already has the server running, the script will detect this and skip restarting.

The browser includes a **Used in project** tab populated by the scan. AI
assistants can also read `.lucide-icons.json` to understand which icons the
project already uses, recommend existing icons for consistency, warn when a new
icon duplicates an existing semantic choice, and estimate refactoring impact.

### Step 2: Tell the user what to do

After starting the server, respond with something like:

> The icon browser is open at http://localhost:5173. Search or browse, then
> click an icon to copy its name. Come back and tell me where to use it
> (e.g. "Trash2 — delete button in the user table row").

Then **stop and wait for the user's next message**. Do not pre-generate code.

### Step 3: Receive the icon name and use it

The user will paste a PascalCase icon name (e.g. `Trash2`, `ChevronRight`,
`UserCircle`) plus a description of where it should go.

When you see a PascalCase name in their message, treat it as a verified
Lucide React icon name (the user picked it from the official library). Do not
second-guess the name or suggest alternatives unless asked.

Generate code following the **Best practices** section below.

### Step 4: Stop the server when done

When the user indicates they're finished ("thanks, that's it", "all done",
"close it"), or when the conversation clearly moves on, run:

```bash
bash scripts/stop.sh
```

You can also leave it running if the user is likely to pick more icons soon.
The server is lightweight and harmless.

## Best practices (follow these when generating code)

### Import

Always import named exports from `lucide-react`:

```jsx
import { Trash2, Edit, Eye } from 'lucide-react';
```

Never use `import * as Icons from 'lucide-react'` — it breaks tree-shaking.

### Sizing — prefer Tailwind classes over props

**Preferred** (uses Tailwind's design system):

```jsx
<Trash2 className="size-5" />
```

**Avoid** (bypasses Tailwind):

```jsx
<Trash2 size={20} />
```

Common sizes:
- `size-3` (12px) — extra small, inside dense UI
- `size-4` (16px) — inside buttons, inline with text
- `size-5` (20px) — default standalone icons
- `size-6` (24px) — emphasized icons, headers
- `size-8` (32px) — hero icons, empty states

If the project is not using Tailwind, use the `size` prop instead.

### Color — use `currentColor` via parent `text-*` class

Lucide icons default to `stroke="currentColor"`, which inherits the CSS
`color` property. Set color via Tailwind text classes:

```jsx
{/* Icon inherits red from button's text color */}
<button className="text-red-500 hover:text-red-700">
  <Trash2 className="size-4" />
  Delete
</button>

{/* Or set directly on the icon */}
<Trash2 className="size-5 text-red-500" />
```

**Avoid** the `color` prop unless you have a specific reason (e.g. dynamic
hex from a database). It bypasses Tailwind and complicates hover/dark mode.

### Stroke width

Default is `2`. Change it with the `strokeWidth` prop:

```jsx
<Trash2 className="size-5" strokeWidth={1.5} />
```

Or with Tailwind arbitrary values:

```jsx
<Trash2 className="size-5 stroke-[1.5]" />
```

Use `1.5` for a softer/lighter look, `2.5` for emphasis. Keep it consistent
across a project.

### Common patterns

**Icon button:**

```jsx
<button
  type="button"
  aria-label="Delete"
  className="p-2 rounded hover:bg-gray-100 text-gray-600 hover:text-red-600"
>
  <Trash2 className="size-4" />
</button>
```

**Icon + text button:**

```jsx
<button className="flex items-center gap-2 px-3 py-2 rounded bg-blue-500 text-white hover:bg-blue-600">
  <Plus className="size-4" />
  Add item
</button>
```

**Loading spinner:**

```jsx
import { Loader2 } from 'lucide-react';

<Loader2 className="size-4 animate-spin text-gray-500" />
```

**Conditional state (active / inactive):**

```jsx
import { cn } from '@/lib/utils'; // or use clsx / classnames

<Heart
  className={cn(
    'size-5 transition-colors',
    isFavorited ? 'fill-red-500 text-red-500' : 'text-gray-400'
  )}
/>
```

Note: `fill-*` fills the icon's interior (Lucide icons default to
`fill="none"`). Combine with `text-*` for a filled look that matches.

**Inside form input (decorative):**

```jsx
<div className="relative">
  <Search className="absolute left-3 top-1/2 -translate-y-1/2 size-4 text-gray-400" />
  <input className="w-full pl-9 pr-3 py-2 border rounded" placeholder="Search..." />
</div>
```

**With link:**

```jsx
<a href="..." className="inline-flex items-center gap-1 text-blue-600 hover:underline">
  Read more
  <ArrowRight className="size-3.5" />
</a>
```

### Accessibility

Icons that convey meaning **without** an accompanying text label need an
`aria-label` on their parent button (or `aria-label` directly + `role="img"`):

```jsx
<button aria-label="Delete user" onClick={handleDelete}>
  <Trash2 className="size-4" />
</button>
```

Icons that are purely decorative (next to text labels) need no aria
attributes — the text label is already accessible.

### Dark mode

Because icons inherit `currentColor`, they Just Work with dark mode if your
parent element uses dark-mode text classes:

```jsx
<button className="text-gray-700 dark:text-gray-300">
  <Settings className="size-5" />
</button>
```

### Performance

- Always use named imports (`import { Trash2 }`) — never namespace imports.
- Don't dynamically construct icon names from strings unless you have to
  (it defeats tree-shaking). If you must, use the [dynamic import pattern
  from Lucide docs](https://lucide.dev/guide/packages/lucide-react#dynamic-imports).
- Each named-import icon adds roughly 1–2 KB to your bundle, so importing
  20 icons is trivial.

## What not to do

- ❌ Don't suggest icons from other libraries (Heroicons, Material, FontAwesome)
  unless the user specifically asks for an alternative.
- ❌ Don't guess icon names. If the user hasn't given you a PascalCase name,
  prompt them to use the icon browser.
- ❌ Don't generate code that uses the `color` prop or the `size` prop when
  Tailwind is available — use className.
- ❌ Don't pre-generate code for multiple icons "in case" the user wants them.
  Wait for the specific selection.

## Examples folder

See `examples/` for reference snippets:
- `examples/best-practices.md` — quick-reference cheat sheet
- `examples/common-patterns.md` — copy-pasteable component recipes

## Troubleshooting

**Browser didn't open automatically:** The user can manually visit `http://localhost:5173`.

**Port 5173 in use:** Edit `scripts/start.sh` and change `PORT=5173` to any free port.

**Server won't start:** Make sure Node.js (≥ 14) is installed. `npx` comes with it. Run `npx --version` to verify.

**Icons look outdated:** The viewer loads `lucide` from `esm.sh` at runtime,
so it's always the latest version. If the user's installed `lucide-react`
version is older, some icons may not exist in their package. Suggest
`npm update lucide-react` if they hit this.
