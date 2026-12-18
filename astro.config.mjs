// @ts-check
import { defineConfig } from 'astro/config'

export default defineConfig({
  // GitHub Pages serves a project repo at https://<user>.github.io/<repo>/,
  // so every URL needs that prefix. The deploy workflow sets BASE_PATH;
  // locally (and for a <user>.github.io repo) it is just '/'.
  // This file runs in Node at build time, so `process` is available here.
  base: process.env.BASE_PATH ?? '/',
})
