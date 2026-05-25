# Lucide React — Best Practices Cheat Sheet

Quick-reference rules for adding Lucide icons to React projects. The AI
assistant follows these when generating code.

## Import

```jsx
// ✅ Named imports (tree-shakeable)
import { Trash2, Edit, Eye } from 'lucide-react';

// ❌ Don't do this — kills tree-shaking, bundles all 1500+ icons
import * as Icons from 'lucide-react';
```

## Sizing

| Where | Tailwind class | Pixel size |
|-------|---------------|------------|
| Inside dense UI (table cells) | `size-3` | 12px |
| Inside buttons, with text | `size-4` | 16px |
| Standalone, default | `size-5` | 20px |
| Emphasized, headers | `size-6` | 24px |
| Hero icons, empty states | `size-8` | 32px |

```jsx
// ✅ Preferred — uses Tailwind design tokens
<Trash2 className="size-5" />

// ⚠️ Works, but bypasses Tailwind
<Trash2 size={20} />
```

If the project doesn't use Tailwind, fall back to `size={20}`.

## Color

Lucide icons inherit `currentColor` by default — the icon's stroke color
matches its parent element's CSS `color`.

```jsx
// ✅ Color set on parent — icon inherits
<button className="text-red-500 hover:text-red-700">
  <Trash2 className="size-4" />
  Delete
</button>

// ✅ Color set directly on icon
<Trash2 className="size-5 text-red-500" />

// ❌ Avoid — bypasses Tailwind system
<Trash2 color="#ef4444" />
```

**Priority** (when multiple are set):
`color` prop → `style={{ color }}` → `className="text-*"` → parent inherit

## Stroke width

Default `2`. Adjust for visual weight:

```jsx
// Softer / lighter look
<Trash2 className="size-5 stroke-[1.5]" />

// Bolder emphasis
<Trash2 className="size-5 stroke-[2.5]" />

// Via prop
<Trash2 className="size-5" strokeWidth={1.5} />
```

Keep stroke width **consistent within a project** — don't mix 1.5 and 2.

## Fill (for solid icons)

Lucide icons are outline-only by default (`fill="none"`). To get a filled
look (e.g., a "favorited" heart):

```jsx
<Heart className="size-5 fill-red-500 text-red-500" />
//                    ^^^^^^^^^^^^^ fills interior
//                                   ^^^^^^^^^^^^^ colors stroke
```

## Accessibility

**Icon-only buttons** need `aria-label`:

```jsx
// ✅
<button aria-label="Delete user" onClick={handleDelete}>
  <Trash2 className="size-4" />
</button>

// ❌ No accessible label
<button onClick={handleDelete}>
  <Trash2 className="size-4" />
</button>
```

**Icon + text** is already accessible — no aria needed:

```jsx
<button>
  <Trash2 className="size-4" />
  Delete
</button>
```

**Decorative icons** (like a search icon inside a labeled search input) can
be hidden from screen readers:

```jsx
<Search className="size-4 text-gray-400" aria-hidden="true" />
```

## Common patterns at a glance

```jsx
// Icon-only button
<button aria-label="Edit" className="p-2 rounded hover:bg-gray-100">
  <Edit className="size-4" />
</button>

// Icon + text button
<button className="flex items-center gap-2 px-3 py-2 rounded bg-blue-500 text-white">
  <Plus className="size-4" />
  Add item
</button>

// Loading state
<Loader2 className="size-4 animate-spin" />

// Conditional fill (toggle)
<Heart className={cn('size-5', isLiked ? 'fill-red-500 text-red-500' : 'text-gray-400')} />

// Search input prefix icon
<div className="relative">
  <Search className="absolute left-3 top-1/2 -translate-y-1/2 size-4 text-gray-400" />
  <input className="pl-9 ..." />
</div>

// Inline with link
<a className="inline-flex items-center gap-1">
  Read more <ArrowRight className="size-3.5" />
</a>
```

## Anti-patterns

```jsx
// ❌ Mixing className and color prop
<Trash2 color="red" className="text-blue-500" />

// ❌ Using size prop with Tailwind project
<Trash2 size={20} className="text-red-500" />

// ❌ Inline style for color
<Trash2 style={{ color: 'red' }} />

// ❌ Hardcoded width/height props
<Trash2 width={20} height={20} />

// ❌ Importing everything
import * as Icons from 'lucide-react';
const IconComponent = Icons['Trash2'];
```
