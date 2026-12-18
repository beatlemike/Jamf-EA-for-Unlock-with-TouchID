#!/bin/zsh --no-rcs

####################################################################################################
#
# Unlock with Touch ID EA
#
####################################################################################################
#
# Description
#
#   This script will list all the users enrolled in Touch ID that have "unlock with fingerprint"
#   enabled. First, check if the system even supports Touch ID. If not, bail out and report
#   unsupported.
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Do The Thing
#
####################################################################################################

# Assume no Touch ID until the hardware proves otherwise
result="Unsupported"
tid_users=()

# Only bother checking users if the hardware supports Touch ID
if /usr/bin/bioutil -rs | /usr/bin/grep -qE "Touch ID functionality|Biometrics functionality"; then

	# Walk every local user with a UID over 500
	for user in $(/usr/bin/dscl . -list /Users UniqueID | /usr/bin/awk '$2 > 500 { print $1 }'); do

		# Skip users without at least one fingerprint enrolled
		/usr/bin/sudo -u "$user" /usr/bin/bioutil -c 2>/dev/null | /usr/bin/grep -qE "[1-9] biometric template" || continue

		# Grab the user's unlock setting and keep them if it's on
		unlock_status=$(/usr/bin/sudo -u "$user" /usr/bin/bioutil -r 2>/dev/null | /usr/bin/awk '/unlock/ && !/Effective/ { print $NF }')
		[[ "$unlock_status" == "1" ]] && tid_users+=("$user")
	done

	# Report who has unlock turned on, or that nobody does
	if [[ -n "${tid_users[*]}" ]]; then
		result="Active Users: ${tid_users[*]}"
	else
		result="Not Enabled for Unlock"
	fi
fi

####################################################################################################
#
# Exit
#
####################################################################################################

echo "<result>${result}</result>"
