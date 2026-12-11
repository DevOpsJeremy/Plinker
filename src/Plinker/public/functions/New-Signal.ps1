function New-Signal {
    param (
        [Parameter(Mandatory)]
        [string] $Name
    )
    return [Plinker.Signal]::new($Name)
}
