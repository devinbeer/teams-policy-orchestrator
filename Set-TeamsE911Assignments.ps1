$EmergencyLocation = [Environment]::GetEnvironmentVariable("TEAMS_LIS_ID")
$Numbers = Get-CsPhoneNumberAssignment -Top 1000 | Select-Object TelephoneNumber, AssignedPstnTargetId, LocationId

foreach ($Number in $Numbers) {
    if (([string])::IsNullOrWhiteSpace($Number.LocationId)) {
        Set-CsPhoneNumberAssignment -TelephoneNumber $Number.TelephoneNumber -LocationID $EmergencyLocation
        write-host $Number.TelephoneNumber
    }
}
