# Common Lucide React Patterns — Copy-Pasteable Recipes

Production-ready snippets for typical icon use cases. Each example assumes
Tailwind CSS is available and `cn()` is a `clsx`/`tailwind-merge` helper.

## 1. Icon-only action button

```jsx
import { Trash2 } from 'lucide-react';

<button
  type="button"
  aria-label="Delete"
  onClick={handleDelete}
  className="inline-flex items-center justify-center size-9 rounded-md text-gray-500 hover:bg-gray-100 hover:text-red-600 transition-colors"
>
  <Trash2 className="size-4" />
</button>
```

## 2. Primary button with leading icon

```jsx
import { Plus } from 'lucide-react';

<button
  type="button"
  onClick={handleCreate}
  className="inline-flex items-center gap-2 px-4 py-2 rounded-md bg-blue-600 text-white text-sm font-medium hover:bg-blue-700 transition-colors"
>
  <Plus className="size-4" />
  Create new
</button>
```

## 3. Loading button with spinner

```jsx
import { Loader2, Save } from 'lucide-react';

<button
  type="button"
  onClick={handleSave}
  disabled={isSaving}
  className="inline-flex items-center gap-2 px-4 py-2 rounded-md bg-blue-600 text-white text-sm font-medium hover:bg-blue-700 disabled:opacity-60"
>
  {isSaving ? (
    <Loader2 className="size-4 animate-spin" />
  ) : (
    <Save className="size-4" />
  )}
  {isSaving ? 'Saving…' : 'Save'}
</button>
```

## 4. Table row actions (view / edit / delete)

```jsx
import { Eye, Pencil, Trash2 } from 'lucide-react';

<div className="flex items-center gap-1">
  <button aria-label="View" className="p-1.5 rounded hover:bg-gray-100 text-gray-500 hover:text-gray-700">
    <Eye className="size-4" />
  </button>
  <button aria-label="Edit" className="p-1.5 rounded hover:bg-gray-100 text-gray-500 hover:text-blue-600">
    <Pencil className="size-4" />
  </button>
  <button aria-label="Delete" className="p-1.5 rounded hover:bg-gray-100 text-gray-500 hover:text-red-600">
    <Trash2 className="size-4" />
  </button>
</div>
```

## 5. Search input with icon prefix

```jsx
import { Search } from 'lucide-react';

<div className="relative">
  <Search
    className="absolute left-3 top-1/2 -translate-y-1/2 size-4 text-gray-400 pointer-events-none"
    aria-hidden="true"
  />
  <input
    type="text"
    placeholder="Search…"
    className="w-full pl-9 pr-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
  />
</div>
```

## 6. Password input with show/hide toggle

```jsx
import { Eye, EyeOff } from 'lucide-react';
import { useState } from 'react';

function PasswordInput() {
  const [show, setShow] = useState(false);

  return (
    <div className="relative">
      <input
        type={show ? 'text' : 'password'}
        className="w-full pl-3 pr-10 py-2 border rounded-md"
      />
      <button
        type="button"
        aria-label={show ? 'Hide password' : 'Show password'}
        onClick={() => setShow(!show)}
        className="absolute right-2 top-1/2 -translate-y-1/2 p-1.5 text-gray-500 hover:text-gray-700 rounded"
      >
        {show ? <EyeOff className="size-4" /> : <Eye className="size-4" />}
      </button>
    </div>
  );
}
```

## 7. Favorite toggle (filled state)

```jsx
import { Heart } from 'lucide-react';
import { cn } from '@/lib/utils';

<button
  type="button"
  aria-label={isFavorited ? 'Remove from favorites' : 'Add to favorites'}
  aria-pressed={isFavorited}
  onClick={() => setFavorited(!isFavorited)}
  className="p-2 rounded-full hover:bg-gray-100 transition-colors"
>
  <Heart
    className={cn(
      'size-5 transition-colors',
      isFavorited ? 'fill-red-500 text-red-500' : 'text-gray-400'
    )}
  />
</button>
```

## 8. Status badge with icon

```jsx
import { CheckCircle2, AlertCircle, XCircle, Clock } from 'lucide-react';

const STATUS_CONFIG = {
  success: { Icon: CheckCircle2, color: 'bg-green-100 text-green-700' },
  error:   { Icon: XCircle,      color: 'bg-red-100 text-red-700' },
  warning: { Icon: AlertCircle,  color: 'bg-amber-100 text-amber-700' },
  pending: { Icon: Clock,        color: 'bg-gray-100 text-gray-700' },
};

function StatusBadge({ status, label }) {
  const { Icon, color } = STATUS_CONFIG[status];
  return (
    <span className={`inline-flex items-center gap-1.5 px-2 py-0.5 rounded-full text-xs font-medium ${color}`}>
      <Icon className="size-3" />
      {label}
    </span>
  );
}
```

## 9. Inline "read more" link

```jsx
import { ArrowRight } from 'lucide-react';

<a
  href="/article"
  className="inline-flex items-center gap-1 text-blue-600 hover:underline group"
>
  Read more
  <ArrowRight className="size-3.5 transition-transform group-hover:translate-x-0.5" />
</a>
```

## 10. Empty state

```jsx
import { Inbox } from 'lucide-react';

<div className="flex flex-col items-center justify-center py-16 text-center">
  <div className="rounded-full bg-gray-100 p-4 mb-4">
    <Inbox className="size-8 text-gray-400" />
  </div>
  <h3 className="text-lg font-medium text-gray-900 mb-1">No messages yet</h3>
  <p className="text-sm text-gray-500">Your inbox is empty. Check back later.</p>
</div>
```

## 11. Sidebar nav item

```jsx
import { Home } from 'lucide-react';
import { cn } from '@/lib/utils';

<a
  href="/"
  className={cn(
    'flex items-center gap-3 px-3 py-2 rounded-md text-sm font-medium transition-colors',
    isActive
      ? 'bg-gray-100 text-gray-900'
      : 'text-gray-600 hover:bg-gray-50 hover:text-gray-900'
  )}
>
  <Home className="size-4" />
  Dashboard
</a>
```

## 12. Dropdown menu trigger

```jsx
import { ChevronDown } from 'lucide-react';

<button
  type="button"
  className="inline-flex items-center gap-1 px-3 py-2 text-sm border rounded-md hover:bg-gray-50"
>
  Options
  <ChevronDown className="size-4 text-gray-500" />
</button>
```

## 13. Sortable table header

```jsx
import { ArrowUpDown, ArrowUp, ArrowDown } from 'lucide-react';

function SortHeader({ label, sortDir, onSort }) {
  const Icon = sortDir === 'asc' ? ArrowUp : sortDir === 'desc' ? ArrowDown : ArrowUpDown;
  return (
    <button
      type="button"
      onClick={onSort}
      className="inline-flex items-center gap-1 text-sm font-medium hover:text-gray-900"
    >
      {label}
      <Icon className={cn('size-3.5', sortDir ? 'text-gray-700' : 'text-gray-400')} />
    </button>
  );
}
```

## 14. Toast notification

```jsx
import { CheckCircle2, X } from 'lucide-react';

<div className="flex items-start gap-3 p-4 bg-white border rounded-lg shadow-md max-w-sm">
  <CheckCircle2 className="size-5 text-green-500 flex-shrink-0 mt-0.5" />
  <div className="flex-1">
    <p className="text-sm font-medium text-gray-900">Saved successfully</p>
    <p className="text-xs text-gray-500 mt-0.5">Your changes are now live.</p>
  </div>
  <button
    aria-label="Dismiss"
    onClick={onDismiss}
    className="text-gray-400 hover:text-gray-600 -mt-1 -mr-1 p-1"
  >
    <X className="size-4" />
  </button>
</div>
```

## 15. Dark mode toggle

```jsx
import { Sun, Moon } from 'lucide-react';

<button
  type="button"
  aria-label={isDark ? 'Switch to light mode' : 'Switch to dark mode'}
  onClick={toggleTheme}
  className="p-2 rounded-md hover:bg-gray-100 dark:hover:bg-gray-800"
>
  {isDark ? (
    <Sun className="size-5 text-amber-500" />
  ) : (
    <Moon className="size-5 text-gray-700" />
  )}
</button>
```
