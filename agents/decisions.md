# Decisions

## 2026-12-21 — Keep one formatting path on save

A custom save hook still called the language server with autoformat disabled. LazyVim now owns the save event and Conform selects tools per project, so one toggle governs formatting across languages.

## 2026-12-21 — Let clangd discover the active compilation database

CMake presets place build files under directories such as `build/Debug`. Forcing clangd to search only `build` skipped the root compilation database and lost compiler flags in a test project. Preserve normal discovery across native and embedded builds.
