_:
# Hard-denied actions and file-path patterns.
#
# Add a command here only if it can cost real money or permanently destroy
# something that cannot be rebuilt or restored. Reversible destructive work
# belongs in allow.nix.
#
# Two categories are policy. `git` protects the checks and the history of a
# repository: a command that disables a check removes the protection itself.
# `package-install` keeps environments defined by Nix, Homebrew or bun: an
# ad-hoc install changes state that no rebuild restores.
{
  commands = [
    # dangerous — permanent, unrecoverable destruction of storage or system
    "diskutil apfs deleteContainer"
    "diskutil apfs deleteVolume"
    "diskutil apfs eraseVolume"
    "diskutil eraseDisk"
    "diskutil eraseVolume"
    "diskutil partitionDisk"
    "diskutil reformat"
    "diskutil secureErase"
    "diskutil unmountDisk force"
    "diskutil zeroDisk"
    "fdisk"
    "mkfs"
    "rm --recursive --force /"
    "rm --recursive --force ~"
    "rm -fr /"
    "rm -fr ~"
    "rm -rf /"
    "rm -rf ~"
    "sudo -i"
    "sudo -s"
    "sudo bash"
    "sudo dd"
    "sudo rm"
    "sudo su"

    # cloud — billable resource creation, or irreversible deletion of a
    # resource holding state that no rebuild recovers.
    "aws cloudformation delete-stack"
    "aws ec2 run-instances"
    "aws ec2 terminate-instances"
    "aws lambda delete-function"
    "aws rds create-db-instance"
    "aws rds delete-db-instance"
    "aws s3 rb"
    "aws s3 rm"

    # infrastructure — removal of every managed resource, and secret-store
    # operations that lock out all clients or replace stored data.
    "tofu apply -destroy"
    "tofu destroy"
    "terraform apply -destroy"
    "terraform destroy"
    "bao policy delete"
    "bao operator raft remove-peer"
    "bao operator raft snapshot restore"
    "bao operator rekey"
    "bao operator seal"
    "vault operator raft remove-peer"
    "vault operator raft snapshot restore"
    "vault operator rekey"
    "vault operator seal"

    # credentials and publishing — actions an agent's own credentials can
    # perform that a filesystem boundary cannot undo.
    "gh auth"
    "gh repo archive"
    "gh repo delete"
    "gh secret"
    # `security dump-keychain` decrypts every item in a keychain (`dump` is
    # its alias; `export` writes keys/certs out). Each item fires an
    # authorization prompt to the operator, and a full dump is never the
    # right way to find one item: `security find-generic-password -s <name>`
    # answers directly, and `list-keychains` still enumerates keychains.
    "security dump"
    "security dump-keychain"
    "security export"
    # Bulk-plaintext forms of `doppler secrets` — every value in a config,
    # decrypted, in one call. A leaked value can't be un-leaked. The safe
    # shapes (`doppler secrets get <name> --plain`, `doppler secrets
    # --only-names`, `doppler run --`) stay in allow.nix; narrowed there
    # rather than matched here, since a prefix deny below would also catch
    # them. `--only-names` must be the first flag after `secrets` for a
    # command to reach the allow rule — any later position falls through
    # to these denies (or, unmatched, to Claude's default prompt).
    "doppler secrets --project"
    "doppler secrets -p"
    "doppler secrets --config"
    "doppler secrets -c"
    "doppler secrets --json"
    "doppler secrets --raw"
    "doppler secrets --plain"
    "doppler secrets download"
    "doppler secrets substitute"
    "doppler configure --json"
    "doppler configure debug"
    "npm publish"
    "cargo publish"

    # email — an agent never sends email by any path. A sent message cannot
    # be recalled. Reading mail and creating drafts stay allowed: drafts sit
    # in the mailbox owner's account until a human sends them. Prefix rules
    # cannot see through a global flag placed before the service name
    # (`gws --format json gmail +send`), so the `gws` wrapper in nix-ai also
    # refuses these subcommands itself; this list is the second layer.
    "gws gmail +forward"
    "gws gmail +reply"
    "gws gmail +reply-all"
    "gws gmail +send"
    "gws gmail users drafts send"
    "gws gmail users messages send"
    "mail"
    "mailx"
    "msmtp"
    "mutt"
    "sendmail"
    "swaks"
    "/usr/sbin/sendmail"

    # git — hook-bypass and history-corruption. Disabling checks removes
    # safeguards; rewriting history can lose repository state.
    "chmod -x .git/hooks/"
    "git -c core.hooksPath"
    "git cherry-pick --no-verify"
    "git commit --no-verify"
    "git commit -n"
    "git config core.hooksPath"
    "git merge --no-verify"
    "git push --force"
    "git push -f"
    "git rebase --no-verify"
    "pre-commit uninstall"
    "rm -rf .git/hooks"
    "rm -rf .git/hooks/"
    "rm .git/hooks"
    "rm .git/hooks/"

    # package-install — ad-hoc installs mutate state managed by Nix or Homebrew.
    # `npm run` / `npm test` are NOT installs and are allowed.
    "bundle install"
    "cargo install"
    "cli-hub install" # these cli-hub commands run what an online list names
    "cli-hub launch"
    "cli-hub matrix install"
    "cli-hub uninstall"
    "cli-hub update"
    "composer install"
    "composer require"
    "conda install"
    "gem install"
    "go install"
    "mamba install"
    "micromamba install"
    "npm ci"
    "npm i"
    "npm install"
    "npx"
    "pip install"
    "pip3 install"
    "pnpm add"
    "pnpm install"
    "pnpx"
    "poetry add"
    "poetry install"
    "python -m pip install"
    "python3 -m pip install"
    "yarn add"
    "yarn install"
  ];

  # An exact deny blocks only the bare invocation. A prefix deny would also
  # match the safe subcommands kept in allow.nix.
  commandsExact = [
    "doppler secrets"
  ];

  # File-path glob patterns denied across all `Read`/`Edit`/`Write` calls.
  # Scoped to files that hold live secret material — a leaked key cannot be
  # un-leaked. Deliberately NOT blanket-blocking `.env.*` or `secrets/**`:
  # those catch committed, non-secret documentation (`.env.example`,
  # `.env.sample`, a `secrets/` docs hierarchy) and blocking them costs real
  # work for no security gain. Only the conventionally-gitignored env
  # variants (`.env`, `.env.local`, `.env.<name>.local`) are denied.
  patterns = [
    "**/*_dsa"
    "**/*_ecdsa"
    "**/*_ed25519"
    "**/*_rsa"
    "**/.env"
    "**/.env.*.local"
    "**/.env.local"
    "**/credentials/**"
    ".env"
    "~/.aws/credentials"
    "~/.gnupg/**"
    "~/.ssh/id_*"
  ];
}
