#requires -Version 5.1
<#
.SYNOPSIS
Retrieves a Key Vault secret with the Azure VM's managed identity and returns metadata.
.EXAMPLE
.\Get-ManagedIdentityKeyVaultSecret.ps1 -VaultName 'keyVault68396066' -SecretName 'SC300-TestSecret'
.NOTES
Run inside the Azure VM with its system-assigned identity enabled. This example uses
public Azure endpoints and retains the Key Vault API version used in the lab.
https://learn.microsoft.com/entra/identity/managed-identities-azure-resources/tutorial-windows-managed-identities-vm-access
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^(?!.*--)[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$')]
    [string]$VaultName,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-zA-Z0-9-]{1,127}$')]
    [string]$SecretName,

    [ValidateRange(1, 120)]
    [int]$TimeoutSec = 15
)

$tokenUri = 'http://169.254.169.254/metadata/identity/oauth2/token' +
    '?api-version=2018-02-01&resource=https%3A%2F%2Fvault.azure.net'
$secretUri = 'https://{0}.vault.azure.net/secrets/{1}?api-version=2016-10-01' -f
    $VaultName, $SecretName

$metadataSession = New-Object Microsoft.PowerShell.Commands.WebRequestSession
$metadataSession.Proxy = New-Object System.Net.WebProxy
$requestOptions = @{
    Method             = 'Get'
    TimeoutSec         = $TimeoutSec
    MaximumRedirection = 0
    ErrorAction        = 'Stop'
    Verbose            = $false
    Debug              = $false
}

$stage = 'token'
$tokenResponse = $null
$secretResponse = $null
$secretHeaders = $null

try {
    $tokenResponse = Invoke-RestMethod @requestOptions -Uri $tokenUri `
        -Headers @{ Metadata = 'true' } -WebSession $metadataSession

    if ([string]::IsNullOrWhiteSpace([string]$tokenResponse.access_token)) {
        throw 'The metadata service did not return an access token.'
    }

    $stage = 'secret'
    $secretHeaders = @{ Authorization = 'Bearer ' + $tokenResponse.access_token }
    $secretResponse = Invoke-RestMethod @requestOptions -Uri $secretUri `
        -Headers $secretHeaders

    if (-not $secretResponse.PSObject.Properties['value'] -or
        [string]::IsNullOrWhiteSpace([string]$secretResponse.id)) {
        throw 'The vault response did not contain the expected secret fields.'
    }

    [pscustomobject]@{
        Id        = [string]$secretResponse.id
        Retrieved = $true
        Enabled   = $secretResponse.attributes.enabled
    }
}
catch {
    $status = ''
    if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
        $status = ' HTTP {0}.' -f [int]$_.Exception.Response.StatusCode
    }

    if ($stage -eq 'token') {
        throw "Managed identity token request failed.$status Run this script inside the intended Azure VM and check its system-assigned identity and metadata connectivity."
    }

    throw "Key Vault retrieval failed.$status Check the vault and secret names, the VM identity's secret permissions, and vault network access."
}
finally {
    $tokenResponse = $null
    $secretResponse = $null
    $secretHeaders = $null
}
