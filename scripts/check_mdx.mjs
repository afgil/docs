// Every page has to compile: Mintlify does not publish one that does not and
// keeps serving its old version without saying so (create-session was stuck
// from 2026-12-01 to 2026-12-31 for a `{…}` outside backticks).
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { compile } from '@mdx-js/mdx';
import remarkFrontmatter from 'remark-frontmatter';
import remarkGfm from 'remark-gfm';

const files = process.argv.length > 2
  ? process.argv.slice(2)
  : execFileSync('git', ['ls-files', '-z', '*.mdx'], { encoding: 'utf8' }).split('\0').filter(Boolean);

let failed = 0;
for (const file of files) {
  try {
    await compile(readFileSync(file, 'utf8'), { remarkPlugins: [remarkGfm, remarkFrontmatter] });
  } catch (error) {
    failed += 1;
    const line = error.line ?? error.place?.line ?? error.place?.start?.line ?? 1;
    console.log(`::error file=${file},line=${line}::${error.reason ?? error.message}. Escapa las llaves (\\{ \\}) o usa comillas invertidas.`);
  }
}
console.log(`${files.length} páginas revisadas, ${failed} con error.`);
process.exit(failed ? 1 : 0);
