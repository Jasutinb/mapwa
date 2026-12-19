param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Publish', 'Delete')]
    [string]$Action,

    [Parameter(Mandatory = $true)]
    [string]$PagesRoot,

    [Parameter(Mandatory = $true)]
    [string]$Branch,

    [string]$SourceDir,
    [string]$CommitSha,
    [string]$RepoSlug,
    [string]$BaseUrl
)

$ErrorActionPreference = 'Stop'
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Write-Utf8File([string]$FilePath, [string]$Text) {
    $parent = Split-Path -Parent $FilePath
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($FilePath, $Text, $utf8NoBom)
}

function Normalize-FeatureBranch([string]$RawBranch) {
    $trimmed = "$RawBranch".Trim()
    if ($trimmed.StartsWith('refs/heads/', [StringComparison]::Ordinal)) {
        $trimmed = $trimmed.Substring('refs/heads/'.Length)
    }
    if (-not $trimmed.StartsWith('feature/', [StringComparison]::Ordinal)) {
        throw "Expected a feature/* branch, got: '$RawBranch'"
    }
    $suffix = $trimmed.Substring('feature/'.Length).Trim('/')
    if ([string]::IsNullOrWhiteSpace($suffix)) {
        throw "Feature branch name after 'feature/' cannot be empty: '$RawBranch'"
    }
    return "feature/$suffix"
}

function Get-BaseSlug([string]$NormalizedBranch) {
    $suffix = $NormalizedBranch.Substring('feature/'.Length).ToLowerInvariant()
    $slug = [regex]::Replace($suffix, '[^a-z0-9]+', '-').Trim('-')
    if ([string]::IsNullOrWhiteSpace($slug)) {
        $slug = 'branch'
    }
    if ($slug.Length -gt 48) {
        $slug = $slug.Substring(0, 48).TrimEnd('-')
    }
    return $slug
}

function Get-BranchHash([string]$NormalizedBranch) {
    $sha256 = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = $utf8NoBom.GetBytes($NormalizedBranch)
        $hashBytes = $sha256.ComputeHash($bytes)
        $hex = -join ($hashBytes | ForEach-Object { $_.ToString('x2') })
        return $hex.Substring(0, 6)
    } finally {
        $sha256.Dispose()
    }
}

function Resolve-RootUrl([string]$ExplicitBaseUrl, [string]$RepositorySlug) {
    if (-not [string]::IsNullOrWhiteSpace($ExplicitBaseUrl)) {
        return $ExplicitBaseUrl.Trim().TrimEnd('/') + '/'
    }
    if (-not [string]::IsNullOrWhiteSpace($RepositorySlug) -and $RepositorySlug.Trim() -match '^([^/]+)/([^/]+)$') {
        $owner = $Matches[1].ToLowerInvariant()
        $repo = $Matches[2]
        return "https://$owner.github.io/$repo/"
    }
    return ''
}

function Read-BuildMeta([string]$DirectoryPath) {
    $metaPath = Join-Path $DirectoryPath 'build-meta.json'
    if (-not (Test-Path -LiteralPath $metaPath)) {
        return $null
    }
    try {
        $raw = [System.IO.File]::ReadAllText($metaPath, $utf8NoBom)
        return ($raw | ConvertFrom-Json)
    } catch {
        return $null
    }
}

function Get-AllPreviews([string]$DevDirectory) {
    $entries = @()
    if (-not (Test-Path -LiteralPath $DevDirectory)) {
        return $entries
    }
    $dirs = Get-ChildItem -LiteralPath $DevDirectory -Directory -ErrorAction SilentlyContinue
    foreach ($dir in $dirs) {
        $meta = Read-BuildMeta $dir.FullName
        if ($null -ne $meta -and -not [string]::IsNullOrWhiteSpace("$($meta.branch)")) {
            $entries += [pscustomobject]@{
                Directory  = $dir.FullName
                Slug       = $dir.Name
                Branch     = "$($meta.branch)"
                Sha        = "$($meta.sha)"
                UpdatedUtc = "$($meta.updated_utc)"
            }
        }
    }
    return @($entries | Sort-Object @{ Expression = { $_.UpdatedUtc }; Descending = $true }, @{ Expression = { $_.Branch }; Descending = $false })
}

function Write-PagesIndex([string]$RootDirectory, [string]$DevDirectory) {
    New-Item -ItemType Directory -Path $RootDirectory -Force | Out-Null
    Write-Utf8File (Join-Path $RootDirectory '.nojekyll') ''

    $previews = Get-AllPreviews $DevDirectory
    $rowsBuilder = [System.Text.StringBuilder]::new()

    if ($previews.Count -eq 0) {
        $null = $rowsBuilder.AppendLine('      <p class="empty">No active <code>feature/*</code> preview builds are currently deployed.</p>')
    } else {
        $null = $rowsBuilder.AppendLine('      <table>')
        $null = $rowsBuilder.AppendLine('        <thead><tr><th>Branch</th><th>Commit</th><th>Updated (UTC)</th><th>Preview</th></tr></thead>')
        $null = $rowsBuilder.AppendLine('        <tbody>')
        foreach ($item in $previews) {
            $encodedBranch = [System.Net.WebUtility]::HtmlEncode($item.Branch)
            $encodedSha = [System.Net.WebUtility]::HtmlEncode($item.Sha)
            $encodedUpdated = [System.Net.WebUtility]::HtmlEncode($item.UpdatedUtc)
            $encodedHref = 'dev/' + [System.Uri]::EscapeDataString($item.Slug) + '/'
            $null = $rowsBuilder.AppendLine("          <tr><td><code>$encodedBranch</code></td><td><code>$encodedSha</code></td><td>$encodedUpdated</td><td><a class=`"play`" href=`"$encodedHref`">Play build</a></td></tr>")
        }
        $null = $rowsBuilder.AppendLine('        </tbody>')
        $null = $rowsBuilder.AppendLine('      </table>')
    }

    $html = @"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Mapwa — Dev Feature Previews</title>
  <style>
    body { font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif; background: #0f172a; color: #e2e8f0; margin: 0; padding: 2rem 1rem; }
    main { max-width: 880px; margin: 0 auto; background: #1e293b; border: 1px solid #334155; border-radius: 12px; padding: 1.5rem 2rem; }
    h1 { margin-top: 0; font-size: 1.5rem; color: #f8fafc; }
    p.sub { color: #94a3b8; margin-top: 0.25rem; margin-bottom: 1.5rem; }
    table { width: 100%; border-collapse: collapse; }
    th, td { text-align: left; padding: 0.75rem 0.5rem; border-bottom: 1px solid #334155; }
    th { color: #94a3b8; font-weight: 600; font-size: 0.875rem; }
    code { background: #0f172a; padding: 0.2rem 0.45rem; border-radius: 6px; color: #cbd5e1; }
    a.play { display: inline-block; background: #2563eb; color: #ffffff; text-decoration: none; padding: 0.35rem 0.75rem; border-radius: 6px; font-weight: 600; font-size: 0.875rem; }
    a.play:hover { background: #1d4ed8; }
    p.empty { color: #94a3b8; font-style: italic; }
  </style>
</head>
<body>
  <main>
    <h1>Mapwa — Dev Feature Previews</h1>
    <p class="sub">Isolated Web builds automatically deployed from active <code>feature/*</code> branches.</p>
$($rowsBuilder.ToString().TrimEnd())
  </main>
</body>
</html>
"@
    Write-Utf8File (Join-Path $RootDirectory 'index.html') $html
}

function Write-Outputs([hashtable]$Values) {
    foreach ($key in $Values.Keys) {
        $val = "$($Values[$key])"
        Write-Host "MAPWA_DEV_PAGES_$($key.ToUpperInvariant())=$val"
    }
    if (-not [string]::IsNullOrWhiteSpace($env:GITHUB_OUTPUT)) {
        $lines = ($Values.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join "`n"
        [System.IO.File]::AppendAllText($env:GITHUB_OUTPUT, "$lines`n", $utf8NoBom)
    }
}

$normalizedBranch = Normalize-FeatureBranch $Branch
$baseSlug = Get-BaseSlug $normalizedBranch
$fullPagesRoot = [IO.Path]::GetFullPath($PagesRoot)
$devRoot = Join-Path $fullPagesRoot 'dev'
$rootUrl = Resolve-RootUrl $BaseUrl $RepoSlug

if ($Action -eq 'Publish') {
    if ([string]::IsNullOrWhiteSpace($SourceDir) -or -not (Test-Path -LiteralPath $SourceDir)) {
        throw "SourceDir does not exist: '$SourceDir'"
    }
    $fullSourceDir = [IO.Path]::GetFullPath($SourceDir)
    $requiredFiles = @('index.html', 'index.js', 'index.wasm', 'index.pck')
    foreach ($fileName in $requiredFiles) {
        $artifactPath = Join-Path $fullSourceDir $fileName
        if (-not (Test-Path -LiteralPath $artifactPath) -or (Get-Item -LiteralPath $artifactPath).Length -le 0) {
            throw "Web export source is missing required non-empty artifact: $artifactPath"
        }
    }

    New-Item -ItemType Directory -Path $devRoot -Force | Out-Null

    $resolvedSlug = $null
    foreach ($existing in (Get-AllPreviews $devRoot)) {
        if ($existing.Branch -eq $normalizedBranch) {
            $resolvedSlug = $existing.Slug
            break
        }
    }

    if (-not $resolvedSlug) {
        $candidateDir = Join-Path $devRoot $baseSlug
        if (-not (Test-Path -LiteralPath $candidateDir)) {
            $resolvedSlug = $baseSlug
        } else {
            $existingMeta = Read-BuildMeta $candidateDir
            if ($null -eq $existingMeta -or "$($existingMeta.branch)" -eq $normalizedBranch) {
                $resolvedSlug = $baseSlug
            } else {
                $resolvedSlug = "$baseSlug-$(Get-BranchHash $normalizedBranch)"
            }
        }
    }

    $targetDir = Join-Path $devRoot $resolvedSlug
    if (Test-Path -LiteralPath $targetDir) {
        Remove-Item -LiteralPath $targetDir -Recurse -Force
    }
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    Copy-Item -Path (Join-Path $fullSourceDir '*') -Destination $targetDir -Recurse -Force

    $shortSha = 'local'
    if (-not [string]::IsNullOrWhiteSpace($CommitSha)) {
        $trimmedSha = $CommitSha.Trim()
        $shortSha = $trimmedSha.Substring(0, [Math]::Min(12, $trimmedSha.Length))
    }

    $metaObject = [ordered]@{
        branch      = $normalizedBranch
        slug        = $resolvedSlug
        sha         = $shortSha
        updated_utc = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    }
    Write-Utf8File (Join-Path $targetDir 'build-meta.json') ($metaObject | ConvertTo-Json)

    Write-PagesIndex $fullPagesRoot $devRoot

    $previewUrl = if ($rootUrl) { "${rootUrl}dev/$resolvedSlug/" } else { "dev/$resolvedSlug/" }
    Write-Outputs @{
        changed     = 'true'
        branch      = $normalizedBranch
        slug        = $resolvedSlug
        preview_url = $previewUrl
        root_url    = $rootUrl
    }
    exit 0
}

# Action -eq 'Delete'
$matchedSlug = $null
$matchedDir = $null

foreach ($existing in (Get-AllPreviews $devRoot)) {
    if ($existing.Branch -eq $normalizedBranch) {
        $matchedSlug = $existing.Slug
        $matchedDir = $existing.Directory
        break
    }
}

if (-not $matchedDir) {
    $fallbackDir = Join-Path $devRoot $baseSlug
    if (Test-Path -LiteralPath $fallbackDir) {
        $fallbackMeta = Read-BuildMeta $fallbackDir
        if ($null -eq $fallbackMeta -or "$($fallbackMeta.branch)" -eq $normalizedBranch) {
            $matchedSlug = $baseSlug
            $matchedDir = $fallbackDir
        }
    }
}

if ($matchedDir -and (Test-Path -LiteralPath $matchedDir)) {
    Remove-Item -LiteralPath $matchedDir -Recurse -Force
    Write-PagesIndex $fullPagesRoot $devRoot
    $previewUrl = if ($rootUrl) { "${rootUrl}dev/$matchedSlug/" } else { "dev/$matchedSlug/" }
    Write-Outputs @{
        changed     = 'true'
        branch      = $normalizedBranch
        slug        = $matchedSlug
        preview_url = $previewUrl
        root_url    = $rootUrl
    }
} else {
    Write-Outputs @{
        changed     = 'false'
        branch      = $normalizedBranch
        slug        = $baseSlug
        preview_url = ''
        root_url    = $rootUrl
    }
}
exit 0
