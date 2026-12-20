# Dotfiles instructions

- If host scope is unclear, confirm Surge, Volt, or both. Put changes for both hosts in shared configuration.
- Make NixOS changes declarative and reproducible from this repo. Fix causes outside the configuration at their source.
- Keep the configuration clean, readable, correct, efficient, and easy to debug.
- Keep `README.md` (English) and `README.fr-CA.md` (French) in sync. When editing either, make the equivalent update in the other as part of the same change.
- Verify each change and stage only its files. Commit as the active agent (e.g. `git -c user.name=Gemini -c user.email=200291788+gemini-code-assist@users.noreply.github.com commit -m "Describe the change"`).
- For the Surge local AI services, client routes, update steps, and checks, start with [Local Qwen 4 on Surge](README.md#local-qwen-4-on-surge).
- Temporary workaround: `modules/system/packages.nix` patches `inputs.antigravity-nix` to launch `antigravity-app` instead of `antigravity` (upstream 2.42.0 rename). Check `jacopone/antigravity-nix` PR #183 when updating inputs, and remove the workaround once fixed upstream.
