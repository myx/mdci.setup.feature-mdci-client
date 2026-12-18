#!/usr/bin/env bash
## Check the devops access setup of a managed machine: account, group membership, authorized key, sudoers fragment.
## Takes: check (default) | fix

set -e

MdciDevopsCheck(){
	local MDSC_CMD="mdci-devops-check"
	local action="${1:-check}" acct="${MDCI_ACCOUNT:-mdci}"
	local acctHome="$(getent passwd "$acct" 2>/dev/null | cut -d: -f6)"

	if [ "$action" = "fix" ] && [ -n "${MDCI_PKEY:-}" ]; then
		sudo myx.common lib/installUser "$acct" "MDCI deploy account"
		sudo myx.common lib/installAuthorizedKey "$acct" "$MDCI_PKEY"
		echo "$MDSC_CMD: fixed account and key of $acct" >&2
		return 0
	fi

	[ -n "$acctHome" ] && echo "OK account $acct (home $acctHome)" || { echo "MISSING account $acct" >&2; return 2; }
	id "$acct" 2>/dev/null | tr ' ' '\n' | grep -q 'beaver-utils' && echo "OK group beaver-utils" || echo "MISSING group beaver-utils"
	[ -s "$acctHome/.ssh/authorized_keys" ] 2>/dev/null && echo "OK authorized_keys" || echo "MISSING authorized_keys"
	[ -f /usr/local/etc/sudoers.d/mdci-deploy ] && echo "OK sudoers.d/mdci-deploy" || echo "MISSING sudoers.d/mdci-deploy"
}

case "$0" in
	*/sh-scripts/mdci-devops-check.fn.sh)
		MdciDevopsCheck "$@"
	;;
esac
