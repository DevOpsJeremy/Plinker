function Register-Classes {
    param (
        $File
    )
    $f = Resolve-Path $File
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($f, [ref]$null, [ref]$null)
    $classes = $ast.FindAll({
        param ($token)
        $token -is [System.Management.Automation.Language.TypeDefinitionAst]
    }, $true)

    $typeAccelerators = [psobject].Assembly.GetType(
        'System.Management.Automation.TypeAccelerators'
    )

    foreach ($class in $classes) {
        if (-not $typeAccelerators::Get.ContainsKey($class.Name)) {
            "$($class.Name) not found in type acc" >> file.txt
        } else {
            "$($class.Name) found in type acc" >> file.txt
        }
$cls = ([system.management.automation.pstypename]::new($class.Name)).Type
'adding class to file:' >> file.txt
$cls >> file.txt
    }
}
