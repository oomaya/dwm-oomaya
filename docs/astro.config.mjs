import { defineConfig } from "astro/config";

export default defineConfig({
  site: "https://oomaya.github.io",
  output: "static",
  build: {
    format: "file"
  },
  markdown: {
    shikiConfig: {
      theme: "github-dark-default",
      wrap: true
    }
  }
});
