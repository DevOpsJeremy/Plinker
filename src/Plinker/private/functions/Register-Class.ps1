function Register-Class {
    [CmdletBinding()]
    param (
        [Parameter(ValueFromPipeline)]
        [string] $Name
    )

    Begin {
        $typeAccelerators = [psobject].Assembly.GetType(
            'System.Management.Automation.TypeAccelerators'
        )
    }
    Process {
        foreach ($className in $Name) {
            $class = ([system.management.automation.pstypename]::new($className)).Type

            if (-not $typeAccelerators::Get.ContainsKey($className)) {
                Write-Verbose "Registering class '$className'"

                $typeAccelerators::Add($className, $class)
            }
        }
    }
}
