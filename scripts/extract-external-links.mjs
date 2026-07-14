import fs from "node:fs";
import MarkdownIt from "markdown-it";

const markdown = new MarkdownIt({ html: false, linkify: false });
const links = new Set();

function collectLinks(tokens) {
  for (const token of tokens) {
    if (token.type === "link_open") {
      const href = token.attrGet("href");
      if (href && /^https?:\/\//i.test(href)) {
        links.add(href);
      }
    }

    if (token.children) {
      collectLinks(token.children);
    }
  }
}

for (const file of process.argv.slice(2)) {
  const source = fs.readFileSync(file, "utf8");
  collectLinks(markdown.parse(source, {}));
}

for (const link of [...links].sort()) {
  process.stdout.write(`${link}\n`);
}
