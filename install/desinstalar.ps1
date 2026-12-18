# Remove o LoDesign instalado por instalar.ps1: o app, os atalhos, a atualizacao automatica e o
# servidor MCP do Claude Desktop. As preferencias do app (em %APPDATA%) e a pasta
# Imagens\LoDesign Claude ficam.
#   powershell -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\Programs\LoDesign\desinstalar.ps1"
$ErrorActionPreference = 'Continue'
if (Get-Process -Name 'LoDesign' -ErrorAction SilentlyContinue) {
  Write-Host 'Feche o LoDesign (salve o que estiver aberto) e rode de novo.'
  exit 1
}
# O Claude Desktop deixa o servidor MCP aberto, e um .exe aberto nao pode ser apagado. Fechar o
# servidor so desconecta o LoDesign do Claude, que ja vai perder o servidor logo abaixo.
Get-Process -Name 'lodesign-cli' -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 500
Unregister-ScheduledTask -TaskName 'LoDesign - atualizar' -Confirm:$false -ErrorAction SilentlyContinue
foreach ($link in @(
    (Join-Path ([Environment]::GetFolderPath('Programs')) 'LoDesign.lnk'),
    (Join-Path ([Environment]::GetFolderPath('Desktop')) 'LoDesign.lnk'),
    (Join-Path ([Environment]::GetFolderPath('Startup')) 'LoDesign - atualizar.lnk'))) {
  Remove-Item $link -ErrorAction SilentlyContinue
}

$folders = @(Join-Path $env:APPDATA 'Claude')
$folders += @(Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Packages') -Directory -Filter 'Claude_*' -ErrorAction SilentlyContinue |
  ForEach-Object { Join-Path $_.FullName 'LocalCache\Roaming\Claude' })
# Desde novembro de 2026 o Claude Desktop guarda seus dados, e esse arquivo, em
# %LOCALAPPDATA%\Claude-Data\<pasta do app>, e nao le mais os lugares acima.
$folders += @(Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Claude-Data') -Directory -ErrorAction SilentlyContinue |
  ForEach-Object { $_.FullName })
foreach ($folder in $folders) {
  $path = Join-Path $folder 'claude_desktop_config.json'
  if (-not (Test-Path $path)) { continue }
  try {
    $config = [IO.File]::ReadAllText($path) | ConvertFrom-Json
    if ($config.mcpServers -and $config.mcpServers.PSObject.Properties['lodesign']) {
      $config.mcpServers.PSObject.Properties.Remove('lodesign')
      Remove-TypeData System.Array -ErrorAction SilentlyContinue
      [IO.File]::WriteAllText($path, ($config | ConvertTo-Json -Depth 32), (New-Object Text.UTF8Encoding $false))
    }
  } catch {
    Write-Host "Aviso: nao deu para tirar o LoDesign de $path ($_)."
  }
}

Set-Location $env:TEMP
Remove-Item (Join-Path $env:LOCALAPPDATA 'Programs\LoDesign') -Recurse -Force
Write-Host 'LoDesign removido.'
