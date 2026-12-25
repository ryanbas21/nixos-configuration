# Identity

[← program notes](index.md)

## Git

The shared profile sets the Git name, noreply email, default branch,
rebase behavior, and aliases in modules/batman/git.nix.

**Commit signing is enabled by default on NixOS only.** The signing
configuration lives in users.batman.home.nixos; the standalone
macOS profile does not require or enable the NixOS GPG key.

The NixOS profile imports the signing subkey from secrets/gpg.age
during Home Manager activation. The primary secret stays in 1Password;
activation checks that only a stub of the primary key is present.
The signing subkey fingerprint is configured in modules/batman/git.nix.

## SSH keys

| Key | Purpose |
|---|---|
| ~/.ssh/id_borg | Agenix identity for user secrets |
| ~/.ssh/git | GitHub SSH authentication |
| Harmonia deploy key | Remote cache-server deployment and cache pushes |

Restore private keys from 1Password during a fresh-machine setup.
See [Bootstrap](../bootstrap.md) and [Secrets](../secrets.md).

## GitHub CLI

gh uses SSH. Run gh auth login once on each machine; authentication
state is not managed by Nix.
