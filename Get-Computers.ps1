# Takes all the computer in an Active Directory environment, selects their names, and places those into the 
# $ComputerNames variable; this will be just an array of strings, which are the names.
$ComputerNames = Get-ADComputer -Filter * | Select-Object -ExpandProperty Name

# Creates an empty array called $Results
$Results = @()

# Loop through each computer name in the array, one at a time, and start an error-handling block that won't stop
# the script if something goes wrong, like not finding a computer with the expected name.

# For the current computer being processed, retrieve its Active Directory object and specifically requests the
# following: name, whether the account is active, description, operating system, data the account was created,
# the full distinguished name path in AD, when the account last logged in, when the password was last changed.
foreach ($ComputerName in $ComputerNames) {
    try {
        $ComputerInfo = Get-ADComputer -Identity $ComputerName -Properties "Name", "Enabled", "Description", 
        "OperatingSystem", "WhenCreated", "DistinguishedName", "LastLogonTimestamp", "PwdLastSet"

# This creates an object, a timestamp, out of the Windows-specific "file time" format, converted here into a 
# human readable format for easier review.
        $LastLogonTimestamp = 
    [DateTime]::FromFileTime($ComputerInfo.LastLogonTimestamp)
        $PwdLastSet = [DateTime]::FromFileTime($ComputerInfo.PwdLastSet)

# This builds an object with fields mapped from the attributes of the computer being examined by the for loop, 
# plus the converted timestamps, then adds that object into an array called $Results.
        $Result = [PSCustomObject]@{
            Name               = $ComputerInfo.Name
            Enabled            = $ComputerInfo.Enabled
            Description        = $ComputerInfo.Description
            OperatingSystem    = $ComputerInfo.OperatingSystem
            WhenCreated        = $ComputerInfo.WhenCreated
            DistinguishedName  = $ComputerInfo.DistinguishedName
            LastLogonTimestamp = $LastLogonTimestamp
            PwdLastSet         = $PwdLastSet
        }

        $Results += $Result
    }

# If anything in the preceding try block fails, e.g. computer not found, permission denied, etc., this cataches 
# that error, prints the message in red, and continues the loop to the next item in $ComputerNames.
    catch {
        Write-Host "Failed to get details for computer: $ComputerName" -ForegroundColor Red
    }
}

# This takes all the computer details gathered in the $Results array and exports them to a CSV file called
# ComputerDetails.csv. If the file needs to be saved elsewhere. update the Path parameter before running.
$Results | Export-Csv -Path 'ComputerDetails.csv' -NoTypeInformation