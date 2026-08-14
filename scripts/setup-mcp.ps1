#Requires -Version 5.1
<#
  Merges the Roblox Studio MCP server entry into a client's config file
  without disturbing any other servers already configured there.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('claude-desktop', 'cursor', 'vscode', 'claude-code')]
    [string]$Client,

    [ValidateSet('project', 'global')]
    [string]$Scope
)

$ErrorActionPreference = 'Stop'

if (-not $Scope) {
    $Scope = if ($Client -in @('vscode', 'claude-code')) { 'project' } else { 'global' }
}

$RobloxStudioCommand = 'cmd.exe'
$RobloxStudioArgs = @('/c', 'cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat')

function Get-ConfigPath {
    param([string]$Client, [string]$Scope)
    switch ($Client) {
        'claude-desktop' { return Join-Path $env:APPDATA 'Claude\claude_desktop_config.json' }
        'cursor' {
            if ($Scope -eq 'project') { return Join-Path (Get-Location) '.cursor\mcp.json' }
            return Join-Path $env:USERPROFILE '.cursor\mcp.json'
        }
        'vscode' {
            if ($Scope -eq 'project') { return Join-Path (Get-Location) '.vscode\mcp.json' }
            return Join-Path $env:APPDATA 'Code\User\mcp.json'
        }
        'claude-code' { return Join-Path (Get-Location) '.mcp.json' }
    }
}

$configPath = Get-ConfigPath -Client $Client -Scope $Scope
$serverKey = if ($Client -eq 'vscode') { 'servers' } else { 'mcpServers' }

$configDir = Split-Path $configPath -Parent
if (-not (Test-Path $configDir)) {
    New-Item -ItemType Directory -Path $configDir -Force | Out-Null
}

if (Test-Path $configPath) {
    $backupPath = "$configPath.$(Get-Date -Format 'yyyyMMddHHmmss').bak"
    Copy-Item $configPath $backupPath
    Write-Host "Backed up existing config to $backupPath"
    $config = Get-Content $configPath -Raw | ConvertFrom-Json
}
else {
    $config = [pscustomobject]@{}
}

if (-not $config.PSObject.Properties[$serverKey]) {
    $config | Add-Member -MemberType NoteProperty -Name $serverKey -Value ([pscustomobject]@{})
}

$serverEntry = if ($Client -in @('vscode', 'claude-code')) {
    [pscustomobject]@{
        type    = 'stdio'
        command = $RobloxStudioCommand
        args    = $RobloxStudioArgs
    }
}
else {
    [pscustomobject]@{
        command = $RobloxStudioCommand
        args    = $RobloxStudioArgs
    }
}

$servers = $config.$serverKey
if ($servers.PSObject.Properties['Roblox_Studio']) {
    $servers.PSObject.Properties.Remove('Roblox_Studio')
}
$servers | Add-Member -MemberType NoteProperty -Name 'Roblox_Studio' -Value $serverEntry

$config | ConvertTo-Json -Depth 10 | Set-Content -Path $configPath -Encoding utf8

Write-Host "Wrote Roblox_Studio MCP server entry to $configPath"
Write-Host 'Restart Studio and your MCP client to pick up the change.'
