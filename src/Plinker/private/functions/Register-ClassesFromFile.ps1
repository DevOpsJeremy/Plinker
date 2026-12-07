function Register-ClassesFromFile {
    [CmdletBinding()]
    param (
        [Parameter(ValueFromPipeline)]
        [string] $File
    )

    Begin {
        #region Functions
        function Get-ClassesFromFile {
            param (
                [string] $File
            )
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($filepath, [ref]$null, [ref]$null)
            return $ast.FindAll({
                param ($token)
                $token -is [System.Management.Automation.Language.TypeDefinitionAst]
            }, $true)
        }
        #endregion Functions

        $typeAccelerators = [psobject].Assembly.GetType(
            'System.Management.Automation.TypeAccelerators'
        )
    }
    Process {
        $filepath = Resolve-Path $File
        $classes = Get-ClassesFromFile $filepath

        $classes.Name | Register-Class
    }
}
