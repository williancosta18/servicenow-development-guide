<#
.SYNOPSIS
  Valida a estrutura do framework de skills antes de publicar/abrir PR.
.EXAMPLE
  pwsh ./scripts/validate-skills.ps1
#>
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$errors = New-Object System.Collections.Generic.List[string]
$warns  = New-Object System.Collections.Generic.List[string]

$skillsDir = Join-Path $root '.github\skills'
foreach ($dir in Get-ChildItem $skillsDir -Directory) {
    $skillFile = Join-Path $dir.FullName 'SKILL.md'
    if (-not (Test-Path $skillFile)) { $errors.Add("[$($dir.Name)] SKILL.md ausente"); continue }
    $c = Get-Content $skillFile -Raw -Encoding UTF8

    if ($c -notmatch '(?s)^---\r?\n(.*?)\r?\n---') { $errors.Add("[$($dir.Name)] frontmatter ausente"); continue }
    $fm = $Matches[1]
    $name = [regex]::Match($fm, '(?m)^name:\s*(.+)$').Groups[1].Value.Trim()
    $desc = [regex]::Match($fm, '(?m)^description:\s*(.+)$').Groups[1].Value.Trim()
    if ($name -ne $dir.Name)            { $errors.Add("[$($dir.Name)] name '$name' difere da pasta") }
    if ($name -notmatch '^[a-z0-9-]+$') { $errors.Add("[$($dir.Name)] name deve ser minúsculas/números/hífen") }
    if ($desc.Length -lt 100)           { $errors.Add("[$($dir.Name)] description curta (<100 chars): inclua o que faz e quando usar") }
    if ($desc.Length -gt 1024)          { $warns.Add("[$($dir.Name)] description muito longa (>1024)") }
    if ($c.Length -gt 12000)            { $warns.Add("[$($dir.Name)] SKILL.md grande (>12k chars): mova detalhes para references/") }

    foreach ($md in Get-ChildItem $dir.FullName -Recurse -Filter *.md) {
        $text = Get-Content $md.FullName -Raw -Encoding UTF8
        foreach ($m in [regex]::Matches($text, '\]\((\.{1,2}/[^)#\s]+)')) {
            $target = Join-Path $md.DirectoryName ($m.Groups[1].Value -replace '/', '\')
            if (-not (Test-Path $target)) { $errors.Add("[$($dir.Name)] link quebrado em $($md.Name): $($m.Groups[1].Value)") }
        }
    }
}

# Confidencialidade: apenas o molde pode existir versionável em projects/
$allowed = @('README.md', 'active-project.example.md', '_template', 'active-project.md')
$projects = Join-Path $root 'projects'
if (Test-Path $projects) {
    foreach ($item in Get-ChildItem $projects) {
        if ($allowed -notcontains $item.Name) {
            $warns.Add("projects/$($item.Name) é contexto real: confirme que está ignorado pelo .gitignore e NÃO será publicado no repositório do framework")
        }
    }
}

# Padrões suspeitos (segredos) no framework
$patterns = 'password\s*[:=]\s*\S+', 'client_secret', 'BEGIN (RSA|PRIVATE)', 'https?://[a-z0-9-]+\.service-now\.com'
foreach ($f in Get-ChildItem $root -Recurse -File -Include *.md, *.ps1 |
         Where-Object { $_.FullName -notmatch '\\projects\\(?!_template)' }) {
    $t = Get-Content $f.FullName -Raw -Encoding UTF8
    foreach ($p in $patterns) {
        if ($t -match $p -and $f.Name -ne 'validate-skills.ps1') {
            $warns.Add("possível dado sensível em $($f.FullName.Substring($root.Length + 1)) (padrão: $p)")
        }
    }
}

foreach ($w in $warns)  { Write-Host "WARN  $w" -ForegroundColor Yellow }
foreach ($e in $errors) { Write-Host "ERRO  $e" -ForegroundColor Red }
Write-Host ("`n{0} skill(s) verificadas | {1} erro(s) | {2} aviso(s)" -f (Get-ChildItem $skillsDir -Directory).Count, $errors.Count, $warns.Count)
if ($errors.Count -gt 0) { exit 1 }
