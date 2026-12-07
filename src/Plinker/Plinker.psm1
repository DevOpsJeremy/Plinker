$private = Join-Path $PSScriptRoot private -Resolve
$public = Join-Path $PSScriptRoot public -Resolve

foreach ($file in Get-ChildItem $public -File -Filter '*.ps1' -Recurse) {
    . $file.FullName
}

foreach ($file in Get-ChildItem $private -File -Filter '*.ps1' -Recurse) {
    . $file.FullName
}

# Get public classes from either a classes/ dir or classes.ps1
$classFiles = Get-ChildItem $public -Filter 'classes*' |
    Get-ChildItem -File -Filter '*.ps1' -Recurse |
    Register-ClassesFromFile

# Get public functions from either a functions/ dir or functions.ps1
Get-ChildItem $public -Filter 'functions*' |
    Get-ChildItem -File -Filter '*.ps1' -Recurse | foreach {
        Export-ModuleMember -Function $_.BaseName
    }
