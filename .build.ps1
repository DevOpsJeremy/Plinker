param (
    [string] $ModuleName = "Plinker",
    [Version] $ModuleVersion = $env:MODULE_VERSION,
    [string] $BuildPath = "./_build",
    [string] $ModulePath = "./src/Plinker",
    [string] $LocalRepositoryName = "local",
    [string] $LocalRepositoryPath = "./_registry",
    [switch] $Public,
    [switch] $Local,
    [switch] $Force,
    [ValidateSet(
        'AllUsers',
        'CurrentUser'
    )]
    [string] $ModuleScope = 'CurrentUser'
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
$version = $ModuleVersion
$moduleScript           = Join-Path $BuildPath "${ModuleName}.psm1"
$moduleManifestSource   = Join-Path $ModulePath "${ModuleName}.psd1"
$moduleManifest         = Join-Path $BuildPath "${ModuleName}.psd1"
$publicPath             = Join-Path $ModulePath 'public'
$privatePath            = Join-Path $ModulePath 'private'
$publicFunctionsPath    = Join-Path $publicPath 'functions'
$privateFunctionsPath   = Join-Path $privatePath 'functions'
$exportedFunctionPaths  = $publicFunctionsPath
if ($Public) {
    $exportedFunctionPaths += $privateFunctionsPath
}
#endregion Variables

#region Functions
function New-BuildItem {
    param (
        [Parameter(Mandatory, Position=0)]
        [string] $Path,
        [Parameter(Position=1)]
        [ValidateSet('File', 'Directory')]
        [string] $Type = 'File',
        [boolean] $Force = $script:Force,
        [ConsoleColor] $Color = 'DarkMagenta',
        [ConsoleColor] $SkippedColor = 'DarkGray'
    )
    $message = "$Type $Path"
    $pathTypes = @{
        File = 'Leaf'
        Directory = 'Container'
    }
    if (Test-Path $Path -PathType $pathTypes[$Type]) {
        Write-Build $SkippedColor "$message skipped."
        return
    }

    Write-Build $Color $message
    New-Item -ItemType $Type $Path -Force:$Force | Out-Null
}
function file($File) {
    New-BuildItem -Type File $File
}
function directory($Directory) {
    New-BuildItem -Type Directory $Directory
}
#endregion Funcitions

task build prepare-build-dir, build-script-module, populate-manifest

task prepare-build-dir -Outputs $BuildPath, $moduleScript {
    directory $BuildPath
    file $moduleScript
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

task build-manifest -Inputs $moduleManifestSource -Outputs $moduleManifest prepare-build-dir, {
    Copy-Item $moduleManifestSource $moduleManifest -Force:$Force
}

task populate-manifest -If {
    if (-not (Test-Path $moduleManifest)) {
        return $true
    }
    $manifestVersion = (Import-PowerShellDataFile $moduleManifest).ModuleVersion
    [version] $manifestVersion -ne [version] $version
} build-manifest, {
    $updateArgs = @{
        Path = $moduleManifest
        ModuleVersion = $version
    }
    Update-PSModuleManifest @updateArgs -Verbose
}

task register-repo -If $Local -Outputs $LocalRepositoryPath {
    directory $LocalRepositoryPath
    Register-PSResourceRepository -Name $LocalRepositoryName -Uri $LocalRepositoryPath -Trusted -Confirm:$false -Force:$Force
}

task install -If $Local register-repo-local, {
    Install-PSResource $ModuleName -Repository $LocalRepositoryName -Confirm:$false -Scope:$ModuleScope -Reinstall:$Force
}

task import {
    Import-Module $ModuleName -Force:$Force
}

task publish -If $Local -Inputs { Get-ChildItem $BuildPath } -Outputs (Join-Path $LocalRepositoryPath "${ModuleName}.${version}.nupkg") build, register-repo, {
    Publish-PSResource -Path $moduleManifest -Repository $LocalRepositoryName -Confirm:$false
}

task clean-build {
    remove $BuildPath
}

task clean-repository {
    remove $LocalRepositoryPath
}

task clean clean-build, clean-repository

