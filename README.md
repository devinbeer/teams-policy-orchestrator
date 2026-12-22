# Teams Voice Policy Orchestrator

A collection of PowerShell scripts, run by a Python wrapper, that apply policies in Microsoft Teams Admin.

1. **Emergency locations:** assigns a default emergency location to every Teams phone number that has none.
2. **App setup policy:** assigns a Teams app setup policy to every voice user (a user with a phone number) who has none.

## Repository contents

| File | Purpose |
| --- | --- |
| `teams_voice_policy_orchestrator.py` | Runs the three PowerShell scripts in order within a single `pwsh-preview` session and streams their output. |
| `Connect-TeamsAdmin.ps1` | Imports the `MicrosoftTeams` module and signs in with `Connect-MicrosoftTeams -DisableWAM`. |
| `Set-TeamsE911Assignments.ps1` | Sets the default emergency location on phone numbers with an empty `LocationId`. |
| `Set-TeamsAppPolicy.ps1` | Grants the app setup policy to voice users with an empty `TeamsAppSetupPolicy`. |

## How it works

The orchestrator runs the scripts in this order, in one PowerShell session so the Teams connection is shared:

1. `Connect-TeamsAdmin.ps1` opens an interactive Teams sign-in.
2. `Set-TeamsE911Assignments.ps1`:
   - Reads the location ID from the `TEAMS_LIS_ID` environment variable.
   - Retrieves up to 1000 numbers with `Get-CsPhoneNumberAssignment -Top 1000`. The cmdlet's `-Top` parameter returns at most 1000 results ([Microsoft, n.d.-a](https://learn.microsoft.com/en-us/powershell/module/microsoftteams/get-csphonenumberassignment?view=teams-ps)).
   - For each number with a blank `LocationId`, calls `Set-CsPhoneNumberAssignment -LocationID` ([Microsoft, n.d.-b](https://learn.microsoft.com/en-us/powershell/module/microsoftteams/set-csphonenumberassignment?view=teams-ps)) and prints the number.
3. `Set-TeamsAppPolicy.ps1`:
   - Retrieves users with a line URI via `Get-CsOnlineUser -AccountType User -Filter {LineURI -ne $null}`.
   - For each user with a blank `TeamsAppSetupPolicy`, calls `Grant-CsTeamsAppSetupPolicy` with the policy named `Teams Phone App Policy` ([Microsoft, n.d.-c](https://learn.microsoft.com/en-us/powershell/module/microsoftteams/grant-csteamsappsetuppolicy?view=teams-ps)) and prints the user's display name and line URI.

Numbers and users that already have a value are skipped, so the scripts can be re-run.

## Prerequisites

- Python 3.
- PowerShell 7 preview, available on `PATH` as `pwsh-preview`.
- The [`MicrosoftTeams`](https://learn.microsoft.com/en-us/powershell/module/microsoftteams/?view=teams-ps) PowerShell module.
- A Teams admin account permitted to modify phone number assignments and assign policies.
- An existing emergency location, with its location ID stored in the `TEAMS_LIS_ID` environment variable.
- An existing Teams app setup policy named `Teams Phone App Policy`.

## Configuration

Set the default emergency location ID before running:

```powershell
# PowerShell
$env:TEAMS_LIS_ID = "<location-id>"
```

```bash
# Bash
export TEAMS_LIS_ID="<location-id>"
```

To use a different policy name, edit `$AppPolicy` in `Set-TeamsAppPolicy.ps1`.

## Usage

Keep all four script files in the same directory, then run:

```bash
python3 teams_voice_policy_orchestrator.py
```

Complete the Teams sign-in prompt. Each phone number or user that is changed is printed to the console. If `pwsh-preview` is not on `PATH`, the orchestrator prints a message and exits. If PowerShell returns a non-zero exit code, the orchestrator reports it.

## Limitations

- Only the first 1000 phone numbers are evaluated. Environments with more numbers need paging with `-Skip`.
- The scripts are chained with `;`, so the assignment scripts still run if the sign-in script fails.
- The scripts make live changes to the tenant and have no dry-run mode.

## License

Released under the [MIT License](LICENSE). Copyright (c) 2026 Devin Beer.
