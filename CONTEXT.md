# Build Context Log

This file tracks what has been done while building `llm-evals` so final documentation can be written accurately.

## Project
- Name: `llm-evals`
- Path: `/Users/apple/Documents/llm-evals`
- Goal: LLM evals dashboard (Rails API + React/Vite frontend + Sidekiq + PostgreSQL)

## Timeline
- 2026-03-13: Created project directory and initialized git repository.
- 2026-03-13: Set default branch to `main`.
- 2026-03-13: Added `.gitignore` with Rails/Env/Node/OS ignores.
- 2026-03-13: Added `README.md` with project overview, stack, and setup note.
- 2026-03-13: Created initial commit: `chore: initial repo setup` (`f7f0987`).
- 2026-03-13: Added remote `origin` as `https://github.com/YOUR_USERNAME/llm-evals.git`.
- 2026-03-13: Push attempt failed in sandbox due to network/DNS restrictions.

## Current Git State
- Branch: `main`
- Latest commit: `f7f0987` (`chore: initial repo setup`)
- Remote: `origin -> https://github.com/YOUR_USERNAME/llm-evals.git`

## Pending Work
- Replace `YOUR_USERNAME` in remote URL with actual GitHub username if needed.
- Push branch to GitHub: `git push -u origin main`.

## How To Keep This Updated
After each meaningful step, append:
1. Date/time
2. Action taken
3. Files changed
4. Command(s) run
5. Result / output summary

- 2026-03-13: Ran `rails new . --api --database=postgresql -T --skip-bundle` via `zsh -lic` (rbenv context). Rails app scaffolded in place.
- 2026-03-13: Replaced `Gemfile` with user-specified content.
- 2026-03-13: Ran `bundle install` via `zsh -lic`; failed with: `Your Ruby version is 3.2.0, but your Gemfile specified 3.3.0`.

## Current Blocker
- Bundler cannot install gems until Ruby version mismatch is resolved (runtime 3.2.0 vs Gemfile 3.3.0).
- 2026-03-13: User selected option to align Gemfile Ruby to local runtime (`3.2.0`).
- 2026-03-13: Updated `Gemfile` ruby line from `3.3.0` to `3.2.0`.
- 2026-03-13: Ran `bundle install` successfully (Rails `7.2.3` and project gems installed).
- 2026-03-13: Ran `rails db:create`; first attempt failed due to `config.load_defaults 8.0` mismatch with Rails 7.2.
- 2026-03-13: Updated `config/application.rb` to `config.load_defaults 7.2`.
- 2026-03-13: Re-ran `rails db:create` successfully.

## Notes
- Rails command output includes a `vite.json` warning from `vite_rails`:
  - `No such file or directory @ rb_sysopen - .../config/vite.json`
- Despite warning, databases were created:
  - `llm_evals_development`
  - `llm_evals_test`
- 2026-03-13: Ran `bundle exec vite install`.
- 2026-03-13: Generated Vite config and frontend setup files, installed npm dependencies, and updated `.gitignore`.
- 2026-03-13: Verified `config/vite.json` now exists and Rails boots (`rails runner "puts :ok"` => `ok`).
- 2026-03-13: Re-ran `bundle exec vite install` from project root.
- 2026-03-13: Installed JS runtime deps: `react react-dom react-router-dom recharts date-fns`.
- 2026-03-13: Dev deps install initially failed because latest `@vitejs/plugin-react` requires Vite 8 while project is on Vite 6.
- 2026-03-13: Installed dev deps using `@vitejs/plugin-react@5` (compatible with Vite 6): `@types/react @types/react-dom @vitejs/plugin-react@5 typescript vitest @testing-library/react @testing-library/jest-dom @testing-library/user-event jsdom`.
- 2026-03-13: Created `frontend/entrypoints/application.ts` from generated sample and renamed to `frontend/entrypoints/application.tsx`.
- 2026-03-13: Replaced `vite.config.ts` with React + Ruby plugin + Vitest config.
- 2026-03-13: Added `tsconfig.json` with `@/* -> frontend/*` path alias.
- 2026-03-13: Added `frontend/test/setup.ts` importing `@testing-library/jest-dom`.
- 2026-03-13: Updated `config/vite.json` `sourceCodeDir` from `app/frontend` to `frontend` to match new frontend directory.
- 2026-03-13: Updated `Procfile.dev` with Rails web process and Sidekiq worker process.
- 2026-03-13: Verified `overmind` and `tmux` already installed (`overmind 2.5.1`, `tmux 3.5a`), so no installation required.
- 2026-03-13: Added `Makefile` with `dev`, `dev-foreman`, `setup`, `test`, and `console` targets.
