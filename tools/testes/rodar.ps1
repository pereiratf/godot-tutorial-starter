# Roda compilação + testes em cada tag de aula do gabarito (ferramenta do autor).
#   powershell -File tools\testes\rodar.ps1                      # todas as tags aula-*
#   powershell -File tools\testes\rodar.ps1 -Tags aula-2.2-c1    # só algumas
#   powershell -File tools\testes\rodar.ps1 -Atual               # só a pasta de trabalho atual
# Os testes vêm SEMPRE da pasta atual (tools/testes), mesmo para tags antigas.
param(
    [string[]]$Tags,
    [switch]$Atual,
    [string]$Godot = $(if ($env:GODOT) { $env:GODOT } else { "C:\Users\felsk\Downloads\Godot_v4.8-stable_mono_win64\Godot_v4.8-stable_mono_win64_console.exe" })
)
$ErrorActionPreference = "Continue"  # git/dotnet/godot escrevem progresso no stderr (no PS 5.1 isso viraria erro)
$repo = (Resolve-Path "$PSScriptRoot\..\..").Path
$testes = "$repo\tools\testes"
$tmp = Join-Path ([IO.Path]::GetTempPath()) "gabarito-testes"

function Test-Pasta([string]$pasta, [string]$rotulo) {
    $r = [ordered]@{ tag = $rotulo; build = "-"; ok = 0; falhas = 0; pulados = 0; erros = 0; status = "" }
    if (Test-Path "$pasta\Plataforma.csproj") {
        $b = & dotnet build "$pasta\Plataforma.csproj" -nologo -v q 2>&1
        $r.build = if ($LASTEXITCODE -eq 0) { "ok" } else { "FALHA" }
        if ($LASTEXITCODE -ne 0) { $b | Select-String "error" | Select-Object -First 5 | ForEach-Object { "   $_" } | Out-Host }
    }
    & $Godot --headless --path $pasta --import 2>&1 | Out-Null
    $saida = & $Godot --headless --fixed-fps 60 --path $pasta --script res://tools/testes/comportamento.gd 2>&1 | ForEach-Object { "$_" }
    $saida | Where-Object { $_ -match '^\[teste\] (FALHA|ok|pulado)' } | ForEach-Object { "   $_" } | Out-Host
    $erros = $saida | Where-Object { $_ -match '^(ERROR|SCRIPT ERROR|USER ERROR)|Unhandled exception' -and $_ -notmatch 'leaked|ObjectDB|RID allocations|resources still in use' }
    $erros | Select-Object -First 8 | ForEach-Object { "   !! $_" } | Out-Host
    $res = $saida | Where-Object { $_ -match 'RESUMO ok=(\d+) falhas=(\d+) pulados=(\d+)' } | Select-Object -Last 1
    if ($res) { $r.ok = [int]$Matches[1]; $r.falhas = [int]$Matches[2]; $r.pulados = [int]$Matches[3] }
    $r.erros = @($erros).Count
    $r.status = if ($r.build -ne "FALHA" -and $res -and $r.falhas -eq 0 -and $r.erros -eq 0) { "OK" } else { "FALHOU" }
    [pscustomobject]$r
}

$resultados = @()
if ($Atual) {
    Write-Host "== pasta atual"
    $resultados += Test-Pasta $repo "(atual)"
} else {
    if (-not $Tags) {
        # uma tag por commit (aula-X-fim e aula-Y-inicio costumam apontar para o mesmo), na ordem do histórico
        $porCommit = @{}
        foreach ($t in git -C $repo tag --list "aula-*") { $c = git -C $repo rev-parse "$t^{commit}"; if (-not $porCommit[$c]) { $porCommit[$c] = $t } elseif ($t -match '-c\d+$') { $porCommit[$c] = $t } }
        $Tags = git -C $repo rev-list --reverse HEAD | Where-Object { $porCommit[$_] } | ForEach-Object { $porCommit[$_] }
    }
    foreach ($tag in $Tags) {
        Write-Host "== $tag"
        $wt = Join-Path $tmp $tag
        if (Test-Path $wt) { git -C $repo worktree remove --force $wt 2>$null; Remove-Item -Recurse -Force $wt -ErrorAction SilentlyContinue }
        git -C $repo worktree add --detach $wt $tag 2>&1 | Out-Null
        New-Item -ItemType Directory -Force "$wt\tools\testes" | Out-Null
        Copy-Item "$testes\comportamento.gd" "$wt\tools\testes\" -Force
        $resultados += Test-Pasta $wt $tag
        git -C $repo worktree remove --force $wt 2>&1 | Out-Null
    }
}
$resultados | Format-Table -AutoSize | Out-Host
if ($resultados | Where-Object status -ne "OK") { exit 1 }
