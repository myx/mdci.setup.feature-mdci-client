#!/usr/bin/env bash
## List/check/add/remove the deploy account's authorized keys on a managed machine.
## Takes: list | check <key> | add <key> | remove <key>

set -e

MdciAuthorizedKeys(){
	local MDSC_CMD="mdci-authorized-keys"
	local action="${1:-}" key="${2:-}" acct="${MDCI_ACCOUNT:-mdci}"
	local acctHome="$(getent passwd "$acct" 2>/dev/null | cut -d: -f6)"

	[ -n "$acctHome" ] || { echo "$MDSC_CMD: ⛔ ERROR: no home for account '$acct'" >&2; return 1; }

	case "$action" in
		list)
			cat "$acctHome/.ssh/authorized_keys" 2>/dev/null || true
		;;
		check)
			[ -n "$key" ] || { echo "$MDSC_CMD: ⛔ ERROR: key required after 'check'" >&2; return 1; }
			if grep -Fq -- "$key" "$acctHome/.ssh/authorized_keys" 2>/dev/null; then echo "authorized"; else echo "not authorized"; return 2; fi
		;;
		add)
			[ -n "$key" ] || { echo "$MDSC_CMD: ⛔ ERROR: key required after 'add'" >&2; return 1; }
			sudo myx.common lib/installAuthorizedKey "$acct" "$key"
		;;
		remove)
			[ -n "$key" ] || { echo "$MDSC_CMD: ⛔ ERROR: key required after 'remove'" >&2; return 1; }
			sudo myx.common lib/installAuthorizedKey "$acct" "$key" --remove
		;;
		*)
			echo "$MDSC_CMD: ⛔ ERROR: unknown action '$action' (list|check|add|remove)" >&2; return 1
		;;
	esac
}

case "$0" in
	*/sh-scripts/mdci-authorized-keys.fn.sh)
		[ -n "${1:-}" ] || { echo "Syntax: mdci-authorized-keys <list|check|add|remove> [key]" >&2; exit 1; }
		MdciAuthorizedKeys "$@"
	;;
esac
