param(
    [Parameter(Mandatory = $true)]
    [string]$PlantUmlJar
)

$ErrorActionPreference = 'Stop'
$jar = (Resolve-Path -LiteralPath $PlantUmlJar).Path
$sourceDirectories = @('diagramas', 'modelagem-de-dados')

foreach ($directory in $sourceDirectories) {
    $source = Join-Path $PSScriptRoot $directory
    foreach ($file in Get-ChildItem -LiteralPath $source -Filter '*.plantuml' -File) {
        $destination = Join-Path $PSScriptRoot ('out\gerados\' + $file.BaseName)
        New-Item -ItemType Directory -Path $destination -Force | Out-Null

        foreach ($format in @('svg', 'png')) {
            & java '-Djava.awt.headless=true' -jar $jar -charset UTF-8 "-t$format" -failfast2 -o $destination $file.FullName
            if ($LASTEXITCODE -ne 0) {
                throw "Falha ao gerar $format para $($file.Name)."
            }
        }
        Write-Output "Gerado $($file.BaseName) em $destination"
    }
}
