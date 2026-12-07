param (
    [string] $ModuleName = "Plinker",
    [string] $BuildPath = "./_build",
    [string] $ModulePath = "./src/Plinker",
    [switch] $Public
)
#region Variables
$recurseScriptsParams = @{
    Filter  = "*.ps1"
    File    = $true
    Recurse = $true
    Exclude = "*.tests.ps1"
}

$env:PSExecutionPolicyPreference = "Bypass"
$CI = [boolean]::TryParse($env:CI, [ref] $null)
$moduleScript         = Join-Path $BuildPath "${ModuleName}.psm1"
$publicPath           = Join-Path $ModulePath 'public'
$privatePath          = Join-Path $ModulePath 'private'
$publicFunctionsPath  = Join-Path $publicPath 'functions'
$privateFunctionsPath  = Join-Path $privatePath 'functions'
$exportedFunctionPaths = $publicFunctionsPath
if ($Public) {
    $exportedFunctionPaths += $privateFunctionsPath
}
#endregion Variables

task build clean-build, prepare-build-dir, build-script-module

task prepare-build-dir -Outputs $BuildPath, $moduleScript {
    New-Item $BuildPath -ItemType Directory -Force:$Force | Out-Null
    New-Item $moduleScript -ItemType File -Force:$Force | Out-Null
}

task assemble-script-module prepare-build-dir, {
    Get-ChildItem $publicPath, $privatePath @recurseScriptsParams |
    Get-Content |
        Out-File $moduleScript -Append -Force:$Force
}

task build-functions -If {
    (Get-ChildItem $exportedFunctionPaths @recurseScriptsParams).Count -gt 0
} assemble-script-module, {
    # Function scripts
    $publicFuncScripts = Get-ChildItem $functionPaths @recurseScriptsParams
    # Get just the function names as an array
    $functionList = $publicFuncScripts.BaseName

    # Join  the function names into a comma-separated list
    # Each function surrounded with apostraphes
    $functionString = $functionList.foreach({ "'$_'" }) -join ','
    "Export-ModuleMember -Function ${functionString}" | Out-File $moduleScript -Append -Force:$Force
}

task build-script-module assemble-script-module, build-functions -Inputs {
    Get-ChildItem $publicPath, $privatePath @recurseScriptsParams
} -Outputs $moduleScript

task clean-build {
    remove $BuildPath
}

task clean clean-build

