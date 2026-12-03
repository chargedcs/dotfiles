# Dotfiles instructions

- Confirm whether a requested configuration change applies to Surge, Volt, or both when the user has not already specified the scope. Put changes for both hosts in shared configuration.
- Make NixOS configuration changes declarative and reproducible from this repository. When the cause is outside the configuration, fix it where it occurs.
- Keep the configuration clean, readable, and easy to debug. Preserve correctness, code quality, and efficiency.
- Verify each completed change and commit it as Codex. Use `git -c user.name=Codex -c user.email=codex@openai.com commit -m "Describe the change"` and stage only the files for that change.
