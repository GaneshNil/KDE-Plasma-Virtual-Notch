# Security and rollback design

The original safety constraint was to keep deployment within the user session
and leave operating-system configuration and other desktop components intact.

## Project-owned recovery

Install and update should snapshot the existing applet package, matching KWin
script, user service, service state, and project settings before replacing them.
Keep the backup outside the public repository with owner-only access. Restore
only those artifacts and settings if deployment fails. Existing applet instances
should survive updates and recover their project preferences after rollback.

The main recovery paths are deactivating the applet and its helper, restoring
the previous package version, and uninstalling while retaining preferences.
Purge is an explicit request to remove retained project preferences and data.
The historical installer has partial rollback. Verify the active release
instructions before using any recovery command.
