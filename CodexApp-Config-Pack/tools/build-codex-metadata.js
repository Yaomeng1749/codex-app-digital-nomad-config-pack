#!/usr/bin/env node
const fs = require('fs');
const path = require('path');

const packRoot = path.resolve(__dirname, '..');
const codexHome = path.join(packRoot, 'codex-home');
const agentsDir = path.join(codexHome, 'agents');
const generatedAgentsDir = path.join(codexHome, 'agents-codex');
const pluginRoot = path.join(codexHome, 'claude-compatible', 'plugins');

function ensureDir(dir) {
  fs.mkdirSync(dir, { recursive: true });
}

function slugify(value) {
  return value
    .toLowerCase()
    .replace(/[^a-z0-9_-]+/g, '-')
    .replace(/^-+|-+$/g, '') || 'agent';
}

function escapeTomlLiteralMultiline(value) {
  return String(value).replace(/'''/g, "''\\'");
}

function readFrontMatter(markdown) {
  if (!markdown.startsWith('---\n')) return [{}, markdown];
  const end = markdown.indexOf('\n---\n', 4);
  if (end === -1) return [{}, markdown];
  const raw = markdown.slice(4, end);
  const body = markdown.slice(end + 5);
  const meta = {};
  for (const line of raw.split('\n')) {
    const idx = line.indexOf(':');
    if (idx === -1) continue;
    const key = line.slice(0, idx).trim();
    let value = line.slice(idx + 1).trim();
    value = value.replace(/^["']|["']$/g, '');
    meta[key] = value;
  }
  return [meta, body.trim()];
}

function reasoningFor(name, text) {
  const combined = `${name}\n${text}`.toLowerCase();
  if (combined.includes('security') || combined.includes('review') || combined.includes('architect')) return 'high';
  if (combined.includes('build') || combined.includes('resolver') || combined.includes('optimizer')) return 'high';
  return 'medium';
}

function sandboxFor(name, text) {
  const combined = `${name}\n${text}`.toLowerCase();
  if (combined.includes('review') || combined.includes('docs') || combined.includes('research')) return 'read-only';
  return 'workspace-write';
}

function buildAgents() {
  ensureDir(generatedAgentsDir);
  const files = fs.existsSync(agentsDir)
    ? fs.readdirSync(agentsDir).filter((file) => file.endsWith('.md')).sort()
    : [];
  const entries = [];

  for (const file of files) {
    const full = path.join(agentsDir, file);
    const markdown = fs.readFileSync(full, 'utf8');
    const [meta, body] = readFrontMatter(markdown);
    const name = slugify(meta.name || path.basename(file, '.md'));
    const description = meta.description || `${name} migrated from Claude Code agent markdown.`;
    const reasoning = reasoningFor(name, `${description}\n${body}`);
    const sandbox = sandboxFor(name, `${description}\n${body}`);
    const instructions = [
      `# ${meta.name || name}`,
      '',
      description,
      '',
      'This role was migrated from Claude Code agent markdown. Follow the original instructions below when this role is selected.',
      '',
      body,
    ].join('\n');
    const toml = [
      'model = "gpt-5.4"',
      `model_reasoning_effort = "${reasoning}"`,
      `sandbox_mode = "${sandbox}"`,
      '',
      "developer_instructions = '''",
      escapeTomlLiteralMultiline(instructions),
      "'''",
      '',
    ].join('\n');
    const target = path.join(generatedAgentsDir, `${name}.toml`);
    fs.writeFileSync(target, toml, 'utf8');
    entries.push({ name, description, file: `agents-codex/${name}.toml` });
  }

  fs.writeFileSync(
    path.join(codexHome, 'agents-codex', 'INDEX.md'),
    [
      '# Codex Agent Wrappers',
      '',
      'These TOML files are generated from the Claude Code agents in `../agents/`.',
      '',
      ...entries.map((entry) => `- ${entry.name}: ${entry.description} (${entry.file})`),
      '',
    ].join('\n'),
    'utf8'
  );

  return entries;
}

function hasDir(dir, name) {
  return fs.existsSync(path.join(dir, name));
}

function buildPluginManifest(name, dir) {
  const packageJson = path.join(dir, 'package.json');
  let pkg = {};
  if (fs.existsSync(packageJson)) {
    try {
      pkg = JSON.parse(fs.readFileSync(packageJson, 'utf8'));
    } catch {}
  }
  const pluginDir = path.join(dir, '.codex-plugin');
  ensureDir(pluginDir);
  const manifest = {
    name,
    version: pkg.version || '0.1.0',
    description: pkg.description || `${name} migrated from Claude Code plugin content for Codex use.`,
    author: typeof pkg.author === 'object' ? pkg.author : { name: String(pkg.author || 'Migrated Claude Code plugin') },
    license: pkg.license || 'UNKNOWN',
    keywords: Array.isArray(pkg.keywords) ? pkg.keywords : ['claude-code', 'codex', 'skills', 'agents'],
    skills: hasDir(dir, 'skills') ? './skills/' : undefined,
    agents: hasDir(dir, 'agents') ? './agents/' : undefined,
    commands: hasDir(dir, 'commands') ? './commands/' : undefined,
    interface: {
      displayName: name,
      shortDescription: pkg.description || `${name} compatibility bundle`,
      longDescription: 'Claude Code plugin content copied into the Codex package. Codex may not natively execute Claude hooks or slash commands, so the package also exposes the underlying skills, agents, commands, and documentation as readable configuration.',
      developerName: typeof pkg.author === 'object' ? pkg.author.name || 'Unknown' : String(pkg.author || 'Unknown'),
      category: 'Coding',
      capabilities: ['Read', 'Write'],
      defaultPrompt: `Use the migrated ${name} Claude Code plugin instructions, skills, agents, and command docs when relevant.`,
    },
  };
  for (const key of Object.keys(manifest)) {
    if (manifest[key] === undefined) delete manifest[key];
  }
  fs.writeFileSync(path.join(pluginDir, 'plugin.json'), `${JSON.stringify(manifest, null, 2)}\n`, 'utf8');
}

function buildPlugins() {
  const dirs = [];
  for (const base of ['marketplaces', 'cache']) {
    const baseDir = path.join(pluginRoot, base);
    if (!fs.existsSync(baseDir)) continue;
    for (const first of fs.readdirSync(baseDir)) {
      const firstPath = path.join(baseDir, first);
      if (!fs.statSync(firstPath).isDirectory()) continue;
      const children = fs.readdirSync(firstPath).filter((child) => fs.statSync(path.join(firstPath, child)).isDirectory());
      if (base === 'cache' && children.length > 0 && children.some((child) => fs.existsSync(path.join(firstPath, child, 'README.md')) || fs.existsSync(path.join(firstPath, child, 'skills')))) {
        for (const child of children) dirs.push([`${first}-${child}`, path.join(firstPath, child)]);
      } else {
        dirs.push([first, firstPath]);
      }
    }
  }

  for (const [name, dir] of dirs) {
    buildPluginManifest(slugify(name), dir);
  }
}

function main() {
  const agents = buildAgents();
  buildPlugins();
  console.log(`Generated ${agents.length} Codex agent wrappers.`);
}

main();
