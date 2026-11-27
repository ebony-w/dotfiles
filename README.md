# dotfiles

Set up a new machine (macOS or Linux/HPC):

```bash
git clone <this-repo> ~/dotfiles && bash ~/dotfiles/bootstrap.sh
exec zsh
```

- `zshrc` is linked to `~/.zshrc`, so edit it here and commit.
- Add a tool: add a line to `TOOLS` in `bootstrap.sh`, then re-run it.
- Add a zsh plugin: add a line to `PLUGINS` in `bootstrap.sh` and its name to the plugin loop in `zshrc`.
- Machine-only settings (module loads, project paths): `~/.zshrc.local`
- Re-running `bootstrap.sh` is safe and also updates the plugins.
