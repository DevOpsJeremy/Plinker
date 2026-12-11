function Register-Class {
    [CmdletBinding()]
    param (
        [Parameter(ValueFromPipeline)]
        [string] $Name,
        [string] $Namespace,
        [switch] $Force
    )

    Begin {
        $typeAccelerators = [psobject].Assembly.GetType(
            'System.Management.Automation.TypeAccelerators'
        )
    }
    Process {
        foreach ($className in $Name) {
            $class = ([System.Management.Automation.PSTypeName]::new($className)).Type

            $accelerator = $className
            if ($PSBoundParameters.ContainsKey('Namespace')) {
                $accelerator = "${Namespace}.${className}"
            }
            if ($typeAccelerators::Get.ContainsKey($accelerator)) {
                if (-not $Force) {
                    continue
                }

                $typeAccelerators::Remove($accelerator)
            }

            Write-Verbose "Registering class '$accelerator'"

            $typeAccelerators::Add($accelerator, $class)
        }
    }
}
