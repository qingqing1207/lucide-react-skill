#!/usr/bin/env node

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const SKIP_DIRS = new Set([
  'node_modules',
  '.next',
  '.git',
  'dist',
  'build',
  'out',
  '.turbo',
  'coverage',
]);

const EXTENSIONS = new Set(['.tsx', '.ts', '.jsx', '.js', '.mjs']);
const NAMESPACE_WARNING =
  'Uses `import * as` which may dynamically reference icons not detected by scan';
const DYNAMIC_WARNING =
  'Uses dynamic import of `lucide-react`, which may reference icons not detected by scan';

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const skillRoot = path.resolve(scriptDir, '..');
const viewerOutputPath = path.join(skillRoot, 'viewer', 'current-project-icons.json');

function normalizeProjectRoot(input) {
  if (!input) {
    throw new Error('Usage: node scripts/scan-project.mjs /absolute/path/to/project');
  }

  let root = input;
  if (process.platform === 'win32' && /^\/[a-zA-Z]\//.test(root)) {
    root = `${root[1].toUpperCase()}:${root.slice(2).replaceAll('/', '\\')}`;
  } else if (process.platform === 'win32' && /^\/mnt\/[a-zA-Z]\//.test(root)) {
    root = `${root[5].toUpperCase()}:${root.slice(6).replaceAll('/', '\\')}`;
  }

  if (!path.isAbsolute(root)) {
    throw new Error(`Project root must be an absolute path: ${input}`);
  }

  const resolved = path.resolve(root);
  const stats = fs.statSync(resolved);
  if (!stats.isDirectory()) {
    throw new Error(`Project root is not a directory: ${resolved}`);
  }
  return resolved;
}

function toPosixRelative(root, filePath) {
  return path.relative(root, filePath).split(path.sep).join('/');
}

function walkFiles(root) {
  const files = [];

  function visit(dir) {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      if (entry.isDirectory()) {
        if (!SKIP_DIRS.has(entry.name)) {
          visit(path.join(dir, entry.name));
        }
        continue;
      }

      if (entry.isFile() && EXTENSIONS.has(path.extname(entry.name))) {
        files.push(path.join(dir, entry.name));
      }
    }
  }

  visit(root);
  return files.sort((a, b) => a.localeCompare(b));
}

function stripImportComments(source) {
  return source
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/\/\/.*$/gm, '');
}

function extractNamedIcons(source) {
  const icons = new Set();
  const namedImportPattern =
    /import\s+(type\s+)?\{([\s\S]*?)\}\s+from\s*['"]lucide-react['"]/g;

  for (const match of source.matchAll(namedImportPattern)) {
    if (match[1]) continue;

    const specifiers = stripImportComments(match[2])
      .split(',')
      .map((part) => part.trim())
      .filter(Boolean);

    for (const specifier of specifiers) {
      const iconMatch = specifier.match(/^([A-Z][A-Za-z0-9]*)(?:\s+as\s+[A-Za-z_$][\w$]*)?$/);
      if (iconMatch) {
        icons.add(iconMatch[1]);
      }
    }
  }

  return [...icons].sort((a, b) => a.localeCompare(b));
}

function extractWarnings(source) {
  const warnings = [];

  if (/import\s+\*\s+as\s+[A-Za-z_$][\w$]*\s+from\s*['"]lucide-react['"]/.test(source)) {
    warnings.push(NAMESPACE_WARNING);
  }

  if (/import\s*\(\s*['"]lucide-react['"]\s*\)/.test(source)) {
    warnings.push(DYNAMIC_WARNING);
  }

  return warnings;
}

function sortObjectKeys(value) {
  return Object.fromEntries(
    Object.entries(value).sort(([a], [b]) => a.localeCompare(b)),
  );
}

function scanProject(projectRoot) {
  const byFile = {};
  const byIconSets = {};
  const warnings = [];

  for (const filePath of walkFiles(projectRoot)) {
    const source = fs.readFileSync(filePath, 'utf8');
    const relativePath = toPosixRelative(projectRoot, filePath);
    const icons = extractNamedIcons(source);

    if (icons.length > 0) {
      byFile[relativePath] = icons;
      for (const icon of icons) {
        if (!byIconSets[icon]) byIconSets[icon] = new Set();
        byIconSets[icon].add(relativePath);
      }
    }

    for (const message of extractWarnings(source)) {
      warnings.push({ file: relativePath, message });
    }
  }

  const byIcon = {};
  for (const [icon, files] of Object.entries(byIconSets)) {
    byIcon[icon] = [...files].sort((a, b) => a.localeCompare(b));
  }

  warnings.sort((a, b) => (
    a.file.localeCompare(b.file) || a.message.localeCompare(b.message)
  ));

  const sortedByFile = sortObjectKeys(byFile);
  const sortedByIcon = sortObjectKeys(byIcon);

  return {
    scannedAt: new Date().toISOString(),
    projectRoot,
    totalIcons: Object.keys(sortedByIcon).length,
    totalFiles: Object.keys(sortedByFile).length,
    byFile: sortedByFile,
    byIcon: sortedByIcon,
    warnings,
  };
}

function writeJSON(filePath, data) {
  fs.mkdirSync(path.dirname(filePath), { recursive: true });
  fs.writeFileSync(filePath, `${JSON.stringify(data, null, 2)}\n`);
}

function main() {
  const projectRoot = normalizeProjectRoot(process.argv[2]);
  const scan = scanProject(projectRoot);
  const projectOutputPath = path.join(projectRoot, '.lucide-icons.json');

  writeJSON(projectOutputPath, scan);
  writeJSON(viewerOutputPath, scan);

  console.log(`✓ Scanned ${scan.totalFiles} files, found ${scan.totalIcons} unique icons`);
}

try {
  main();
} catch (error) {
  console.error(error instanceof Error ? error.message : String(error));
  process.exit(1);
}
