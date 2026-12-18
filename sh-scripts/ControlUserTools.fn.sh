#!/usr/bin/env bash
## Runs an account project's install fragment on the servers a project selector names, over the logins their targets carry.
## Takes: <account-project> <project-selector> [--execute [<ExecuteParallel option>...]], such as --ssh-user. Without --execute it only lists the targets.

set -e
[ -d "$MMDAPP" ] || (echo 'ERROR: $MMDAPP is not set or not a directory!' >&2 && exit 1)

ControlUserTools(){

	local MDSC_CMD="ControlUserTools"
	[ -z "$MDSC_DETAIL" ] || echo "> $MDSC_CMD $@" >&2

	if [ -z "${1:-}" ] || [ -z "${2:-}" ] ; then
		echo "$MDSC_CMD: ⛔ ERROR: account project and project selector arguments required!" >&2
		return 1
	fi

	local accountFragment
	for accountFragment in "$MMDAPP/source"/*/*/"$1"/host/install/account-*-setup.txt ; do break ; done
	if [ ! -f "$accountFragment" ] ; then
		echo "$MDSC_CMD: ⛔ ERROR: no 'account-*-setup.txt' install fragment in account project '$1'!" >&2
		return 1
	fi

	local targetSelector="$2"
	shift 2

	if [ "--execute" != "${1:-}" ] ; then
		echo "$MDSC_CMD: dry run, targets only. Fragment: ${accountFragment#"$MMDAPP/source/"}. Add --execute to run it." >&2
		ExecuteParallel.fn.sh --select-projects "$targetSelector" --display-targets
		return 0
	fi
	shift

	ExecuteParallel.fn.sh --select-projects "$targetSelector" --no-sleep --non-interactive "$@" --execute-script "$accountFragment" sh
}

case "$0" in
	*/sh-scripts/ControlUserTools.fn.sh)
		if [ -z "$1" ] || [ "$1" = "--help" ] ; then
			. "$MMDAPP/source/myx/mdci-packages-myx/setup.feature-mdci-client/sh-lib/help/Help.ControlUserTools.include"
			exit 1
		fi

		ControlUserTools "$@"
	;;
esac
