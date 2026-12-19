# setup.feature-mdci-client

The MDCI deploy client's shared half: the narrow sudoers fragment, the admin
group membership fragment, and the rig commands that manage a machine's deploy
account.

Two of the three deploy clients require it: `client.deploy-mdv` and
`cloud.dev/deploy.client-dev`. `client.deploy-mel` does not require it yet. It
supplies its parts once, so the deploy clients stay thin and the same deploy
access applies in every namespace.

## Requires

- `standard/setup.machine-freebsd` — the FreeBSD floor. It installs `sudo` and
  syncs every project's `data/sudoers.d/` into `/usr/local/etc/sudoers.d/`.

## What it supplies

- `data/sudoers.d/mdci-deploy` — the narrow allow for the `mdci` user and for
  the `mdci` group. It names the install helpers, `pw`, `chmod`, `chown`,
  `mkdir`, `ps`, `kill` and `/usr/local/sbin/mdci-*`, with `NOPASSWD`.
- `host/install/common-mdci-client-membership.txt` — adds every `USER_LIST`
  user to the `MDCI_USER` group, so an admin runs the same sudoers and service
  commands. It runs before the other install fragments.
- `sh-scripts/` — the rig commands below.

## Rig commands

- `ControlUserTools.fn.sh <account-project> <project-selector> [--execute …]` —
  runs an account project's `account-*-setup.txt` fragment on the selected
  hosts, over the logins their targets carry. Without `--execute` it lists the
  targets only.
- `mdci-authorized-keys.fn.sh list|check|add|remove [key]` — lists or changes
  the deploy account's authorized keys on a managed machine. An add or remove
  goes through `myx.common lib/installAuthorizedKey` under `sudo`.
- `mdci-devops-check.fn.sh check|fix` — checks the account, the group
  membership, the authorized key and the sudoers fragment. `fix` installs the
  account and its `MDCI_PKEY` key when the variable is set.

## Related

`setup.machine-freebsd` syncs `data/sudoers.d/` from every project in the host's
index sequence. A deploy that requires this project therefore lands its fragment
with no declaration of its own. The `mdci-*` service commands of
`setup.machine-mdci` match the `/usr/local/sbin/mdci-*` allow here.
