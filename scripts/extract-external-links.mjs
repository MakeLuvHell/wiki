import fs from "node:fs";
import MarkdownIt from "markdown-it";

const markdown = new MarkdownIt({ html: false, linkify: false });
const links = new Set();

function collectLinks(tokens) {
  for (const token of tokens) {
    const url =
      token.type === "link_open"
        ? token.attrGet("href")
        : token.type === "image"
          ? token.attrGet("src")
          : null;

    if (url && /^https?:\/\//i.test(url)) {
      links.add(url);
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
