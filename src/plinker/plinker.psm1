
class SomeThing {
    [string] $Name = 'foo'
}
$typeAccelerators = [psobject].Assembly.GetType(
    'System.Management.Automation.TypeAccelerators'
)
if (-not $typeAccelerators::Get.ContainsKey('Widget')) {
    # $typeAccelerators::Add('SomeThing', [SomeThing])
}

foreach ($file in Get-ChildItem public -File -Filter '*.ps1' -Recurse) {
    . $file.FullName
}

foreach ($file in Get-ChildItem private -File -Filter '*.ps1' -Recurse) {
    . $file.FullName
}
Register-Classes ./public/classes.ps1
