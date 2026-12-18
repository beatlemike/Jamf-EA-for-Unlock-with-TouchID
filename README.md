<img src="TouchID%20Unlock%20EA%20Icon.png" alt="TouchID Unlock EA" width="128">

# Unlock with Touch ID EA
![platform][platform-Jamf-shield] ![language][language-zshell-shield]

**macOS** extension attribute for use in **Jamf** that reports which users enrolled in Touch ID have **unlock with fingerprint** enabled.

---

## Overview

| Extension Attribute | Checks Hardware Support | Checks Fingerprint Enrollment | Reports Unlock Status |
|---------------------|-------------------------|-------------------------------|-----------------------|
| [Unlock with Touch ID EA](Unlock%20with%20Touch%20ID%20EA.zsh) | ✅ | ✅ | ✅ |

---

## Table of Contents

- [What It Does](#what-it-does)
- [Where It Looks](#where-it-looks)
- [How It Works](#how-it-works)
- [Usage](#usage)
- [Notes for Developers](#notes-for-developers)

---

## What It Does

- Confirms the Mac computer supports Touch ID or Biometrics
- Finds local users with at least one fingerprint enrolled
- Reports which of those users have **unlock with fingerprint** enabled

---

## Where It Looks

**Biometrics tool:**
```
/usr/bin/bioutil
```

**System-level paths:**
- `/usr/bin/dscl . -list /Users UniqueID` (local user accounts)

---

## How It Works

1. **Check Touch ID support**
   - Runs `bioutil -rs` and looks for Touch ID or Biometrics functionality
   - Reports `Unsupported` if neither is found

2. **Find local users**
   - Lists local accounts with `dscl` and keeps only those with a UID over 500

3. **Check fingerprint enrollment**
   - Runs `bioutil -c` as each user and skips anyone without at least one biometric template

4. **Check unlock status**
   - Runs `bioutil -r` as each enrolled user and keeps anyone with unlock set to `1`
   - Reports the matching users, or `Not Enabled for Unlock` if there are none

---

## Usage

Intended to be deployed as a Jamf Pro extension attribute:

- Must be run as root (satisfied when run via Jamf Pro)
- Runs on all managed Mac computers at inventory update
- Requires `bioutil` (standard on supported macOS versions)

**Results:**

| Result | Description |
|--------|-------------|
| `Active Users: <username>` | One or more users have Touch ID unlock enabled |
| `Not Enabled for Unlock` | No users have Touch ID unlock enabled |
| `Unsupported` | Mac computer does not support Touch ID or Biometrics |

---

## Notes for Developers

- Uses `bioutil -rs` to confirm hardware support before checking any users
- Only evaluates users with a UID over 500 to skip system accounts
- Runs `bioutil` with `sudo -u` because enrollment and unlock settings are stored per user
- Matches `[1-9] biometric template` in `bioutil -c` output to find users with at least one fingerprint
- Uses `$NF` in awk to handle spacing variation in `bioutil -r` output, and skips the `Effective` unlock line
- Although Apple currently limits Touch ID unlock to the active session user, an array is used to capture all qualifying users in case behavior changes

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green
