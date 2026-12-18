#!/usr/bin/env node
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT_DIR = __dirname;
const SRC_DIR = path.join(ROOT_DIR, 'src');
const ENTRY_FILE = path.join(SRC_DIR, 'entry.lua');
const DEFAULT_OUT = path.join(ROOT_DIR, 'darkdex.lua');

const INCLUDE_RE = /^([ \t]*)--[ \t]*@include[ \t]+"([^"]+)"[ \t]*$/;
const MODULE_RE = /^([ \t]*)--[ \t]*@module[ \t]+"([^"]+)"[ \t]+"([^"]+)"[ \t]*$/;

function parseArgs(argv) {
	const opts = {
		out: DEFAULT_OUT,
		watch: false,
		check: false,
	};
	for (let i = 0; i < argv.length; i++) {
		const arg = argv[i];
		if (arg === '--watch' || arg === '-w') {
			opts.watch = true;
		} else if (arg === '--check' || arg === '-c') {
			opts.check = true;
		} else if ((arg === '--out' || arg === '-o') && argv[i + 1]) {
			opts.out = path.resolve(ROOT_DIR, argv[++i]);
		}
	}
	return opts;
}

function normalizeNewlines(content) {
	return content.replace(/\r\n/g, '\n').replace(/\r/g, '\n');
}

function resolveFile(filePath, stack, stats) {
	const absPath = path.resolve(filePath);
	if (stack.has(absPath)) {
		const chain = [...stack, absPath].map((p) => path.relative(ROOT_DIR, p)).join(' -> ');
		throw new Error(`Circular include detected: ${chain}`);
	}
	if (!fs.existsSync(absPath)) {
		throw new Error(`Missing source file: ${path.relative(ROOT_DIR, absPath)}`);
	}

	stack.add(absPath);
	stats.files.add(absPath);

	const raw = normalizeNewlines(fs.readFileSync(absPath, 'utf8'));
	const lines = raw.split('\n');
	// Preserve clean join without adding stray blank lines at EOF
	if (lines.length > 0 && lines[lines.length - 1] === '') {
		lines.pop();
	}

	const dir = path.dirname(absPath);
	const out = [];

	for (let i = 0; i < lines.length; i++) {
		const line = lines[i];

		const modMatch = line.match(MODULE_RE);
		if (modMatch) {
			const [, indent, modName, relPath] = modMatch;
			const target = path.resolve(dir, relPath);
			stats.modules.push(modName);
			const modContent = resolveFile(target, stack, stats);
			out.push(`${indent}["${modName}"] = function()`);
			out.push(modContent);
			out.push(`${indent}end,`);
			continue;
		}

		const incMatch = line.match(INCLUDE_RE);
		if (incMatch) {
			const [, , relPath] = incMatch;
			const target = path.resolve(dir, relPath);
			const incContent = resolveFile(target, stack, stats);
			out.push(incContent);
			continue;
		}

		out.push(line);
	}

	stack.delete(absPath);
	return out.join('\n');
}

function build(opts) {
	const startedAt = process.hrtime.bigint();
	const stats = {
		files: new Set(),
		modules: [],
	};

	const compiled = resolveFile(ENTRY_FILE, new Set(), stats) + '\n';
	const lineCount = compiled.split('\n').length - 1;
	const byteSize = Buffer.byteLength(compiled, 'utf8');
	const elapsedMs = Number(process.hrtime.bigint() - startedAt) / 1e6;

	if (!opts.check) {
		fs.writeFileSync(opts.out, compiled, 'utf8');
	}

	const outRel = path.relative(ROOT_DIR, opts.out) || opts.out;
	const modeLabel = opts.check ? 'CHECK OK' : 'BUILT';
	console.log(
		`[darkdex] ${modeLabel} ${outRel} | ${stats.files.size} files | ${stats.modules.length} modules (${stats.modules.join(', ')}) | ${lineCount} lines | ${(byteSize / 1024).toFixed(1)} KB | ${elapsedMs.toFixed(1)} ms`
	);
	return true;
}

function main() {
	const opts = parseArgs(process.argv.slice(2));

	try {
		build(opts);
	} catch (err) {
		console.error(`[darkdex] BUILD FAILED: ${err.message}`);
		if (!opts.watch) {
			process.exit(1);
		}
	}

	if (opts.watch) {
		console.log(`[darkdex] Watching ${path.relative(ROOT_DIR, SRC_DIR)} for changes...`);
		let timer = null;
		fs.watch(SRC_DIR, { recursive: true }, (_eventType, filename) => {
			if (!filename || !filename.endsWith('.lua')) return;
			clearTimeout(timer);
			timer = setTimeout(() => {
				try {
					build(opts);
				} catch (err) {
					console.error(`[darkdex] BUILD FAILED: ${err.message}`);
				}
			}, 80);
		});
	}
}

main();
