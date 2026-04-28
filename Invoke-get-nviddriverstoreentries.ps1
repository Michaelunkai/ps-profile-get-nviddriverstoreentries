$__extractedFunctionName = 'Get-NvidDriverStoreEntries'
$__extractedCommandName = 'Get-NvidDriverStoreEntries'
$__extractedScriptPath = $PSCommandPath
$__extractedArgs = @($args)
if ($__extractedArgs -contains '-SelfTest') {
    [pscustomobject]@{
        Function = $__extractedFunctionName
        Command = $__extractedCommandName
        Script = $__extractedScriptPath
        Exists = [bool](Test-Path -LiteralPath $__extractedScriptPath)
        Mode = 'SelfTest'
    } | ConvertTo-Json -Compress
    return
}

function Get-NvidDriverStoreEntries {
    $raw = pnputil /enum-drivers 2>&1
    $entries = @()
    $current = @{}

    foreach ($line in $raw) {
        if ([string]::IsNullOrWhiteSpace($line)) {
            if ($current['Published Name']) {
                $entries += [pscustomobject]@{
                    PublishedName = $current['Published Name']
                    OriginalName  = $current['Original Name']
                    ProviderName  = $current['Provider Name']
                    ClassName     = $current['Class Name']
                    DriverVersion = $current['Driver Version']
                }
                $current = @{}
            }
            continue
        }

        if ($line -match '^\s*([^:]+):\s*(.*)$') {
            $current[$matches[1].Trim()] = $matches[2].Trim()
        }
    }

    if ($current['Published Name']) {
        $entries += [pscustomobject]@{
            PublishedName = $current['Published Name']
            OriginalName  = $current['Original Name']
            ProviderName  = $current['Provider Name']
            ClassName     = $current['Class Name']
            DriverVersion = $current['Driver Version']
        }
    }

    return $entries
}

& $__extractedCommandName @__extractedArgs