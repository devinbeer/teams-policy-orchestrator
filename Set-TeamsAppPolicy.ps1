$Users = Get-CsOnlineUser -AccountType User -Filter {LineURI -ne $null} | Select-Object DisplayName, LineURI, TeamsAppSetupPolicy, Identity
$AppPolicy = "Teams Phone App Policy"

foreach ($User in $Users) {
    if (([string])::IsNullOrWhiteSpace($User.TeamsAppSetupPolicy)) {
        Grant-CsTeamsAppSetupPolicy -Identity $User.Identity -PolicyName $AppPolicy
        Write-Host "$($User.DisplayName) - $($User.LineUri)"
    }
}
