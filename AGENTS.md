# Dotfiles instructions

- If host scope is unclear, confirm Surge, Volt, or both. Put changes for both hosts in shared configuration.
- Make NixOS changes declarative and reproducible from this repo. Fix causes outside the configuration at their source.
- Keep the configuration clean, readable, correct, efficient, and easy to debug.
- Keep `README.md` (English) and `README.fr-CA.md` (French) in sync. When editing either, make the equivalent update in the other as part of the same change.
- Verify each change and stage only its files. Commit as Codex with `git -c user.name=Codex -c user.email=codex@openai.com commit -m "Describe the change"`.
