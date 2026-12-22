#Requires -Version 5.1

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$failures = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]
$information = New-Object System.Collections.Generic.List[string]

function Add-Failure([string]$Message) {
    $script:failures.Add($Message) | Out-Null
}

function Add-Warning([string]$Message) {
    $script:warnings.Add($Message) | Out-Null
}

function Add-Information([string]$Message) {
    $script:information.Add($Message) | Out-Null
}

function Join-RepositoryPath([string]$Root, [string]$RelativePath) {
    if ([string]::IsNullOrWhiteSpace($Root)) {
        throw 'Repository root must not be empty.'
    }
    if ([string]::IsNullOrWhiteSpace($RelativePath)) {
        throw 'Repository-relative path must not be empty.'
    }
    if ($RelativePath.Contains('\')) {
        throw "Repository-relative path must use '/' separators: $RelativePath"
    }
    if ($RelativePath -match '^[A-Za-z]:' -or
        $RelativePath.StartsWith('/') -or
        $RelativePath.EndsWith('/') -or
        $RelativePath -match '(^|/)\.{1,2}(/|$)') {
        throw "Repository-relative path is not canonical: $RelativePath"
    }

    $components = $RelativePath -split '/'
    if ($components.Count -eq 0) {
        throw "Repository-relative path is not canonical: $RelativePath"
    }

    $path = [IO.Path]::GetFullPath($Root)
    foreach ($component in $components) {
        if ([string]::IsNullOrWhiteSpace($component) -or $component -eq '.' -or $component -eq '..') {
            throw "Repository-relative path is not canonical: $RelativePath"
        }
        $path = Join-Path -Path $path -ChildPath $component
    }

    return [IO.Path]::GetFullPath($path)
}

function Test-MarketplaceRoot([string]$Path) {
    return (
        [IO.Directory]::Exists($Path) -and
        [IO.Directory]::Exists((Join-RepositoryPath $Path '.github')) -and
        [IO.Directory]::Exists((Join-RepositoryPath $Path 'docs'))
    )
}

$candidateRoots = New-Object System.Collections.Generic.List[string]
$scriptParent = $null
if ($PSScriptRoot) {
    $scriptParent = Split-Path -Parent $PSScriptRoot
}
if ($scriptParent) {
    $candidateRoots.Add([IO.Path]::GetFullPath($scriptParent)) | Out-Null
}
$candidateRoots.Add([IO.Path]::GetFullPath((Get-Location).Path)) | Out-Null
if ((Get-Location).Path) {
    $candidateRoots.Add([IO.Path]::GetFullPath((Join-Path (Get-Location).Path '..'))) | Out-Null
}

$root = $null
$seenRoots = @{}
foreach ($candidate in $candidateRoots) {
    if (-not $seenRoots.ContainsKey($candidate) -and (Test-MarketplaceRoot $candidate)) {
        $root = $candidate
        break
    }
    $seenRoots[$candidate] = $true
}

if (-not $root) {
    Write-Output 'Marketplace Harness Validation'
    Write-Output 'Scope: Structural Harness/document validation'
    Write-Output '[INCOMPLETE] Repository root could not be established from PSScriptRoot or the current directory.'
    Write-Output 'Exit code: 3'
    exit 3
}

$requiredFiles = @(
    '.github/copilot-instructions.md',
    '.github/agents/planning.agent.md',
    '.github/agents/implementation.agent.md',
    '.github/agents/code-review.agent.md',
    '.github/skills/clean-architecture-development/SKILL.md',
    '.github/skills/ef-core-sql-server/SKILL.md',
    '.github/skills/business-requirements-adr-compliance/SKILL.md',
    '.github/skills/testing-and-verification/SKILL.md',
    'docs/01-business-requirements.md',
    'docs/02-system-architecture.md',
    'docs/03-database-design.md',
    'docs/04-coding-standards.md',
    'docs/05-development-workflow.md',
    'docs/Decisions/ADR-001-store-ownership.md',
    'docs/Decisions/ADR-002-multi-store-order-architecture.md',
    'docs/Decisions/ADR-003-inventory-and-stock-management.md'
)

$requiredDirectories = @(
    '.github',
    '.github/agents',
    '.github/skills',
    'docs',
    'docs/Decisions',
    'src',
    'tests'
)

foreach ($relative in $requiredFiles) {
    $path = Join-RepositoryPath $root $relative
    if (-not [IO.File]::Exists($path)) {
        Add-Failure ("Required file missing: $relative")
    }
}

foreach ($relative in $requiredDirectories) {
    $path = Join-RepositoryPath $root $relative
    if (-not [IO.Directory]::Exists($path)) {
        Add-Failure ("Required directory missing: $relative")
    }
}

function Get-TextFile([string]$Path, [string]$RelativePath) {
    if (-not [IO.File]::Exists($Path)) {
        return $null
    }
    try {
        return [IO.File]::ReadAllText($Path)
    }
    catch {
        Add-Failure ("Could not read $RelativePath`: $($_.Exception.Message)")
        return $null
    }
}

function Get-BoundedFrontmatter([string]$Text, [string]$RelativePath) {
    if ($null -eq $Text) {
        return $null
    }

    $lines = [regex]::Split($Text, "\r?\n")
    if ($lines.Count -lt 3) {
        Add-Failure ("$RelativePath has no bounded frontmatter.")
        return $null
    }

    $first = $lines[0].Trim()
    if ($first -ne '---') {
        Add-Failure ("$RelativePath must begin with a frontmatter delimiter. First line: [$first]")
        return $null
    }

    $closingIndex = -1
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq '---') {
            $closingIndex = $i
            break
        }
    }

    if ($closingIndex -lt 0) {
        Add-Failure ("$RelativePath frontmatter has no closing delimiter.")
        return $null
    }

    $body = ($lines | Select-Object -Skip ($closingIndex + 1)) -join "`n"
    $fields = @{}
    for ($i = 1; $i -lt $closingIndex; $i++) {
        $line = $lines[$i]
        if ($line -match '^([A-Za-z][A-Za-z0-9_-]*)\s*:\s*(.*)$') {
            $fields[$Matches[1]] = $Matches[2].Trim()
        }
    }

    return @{
        Fields = $fields
        Body = $body
    }
}

function Get-ScalarValue([string]$Value) {
    if ($null -eq $Value) {
        return $null
    }
    $value = $Value.Trim()
    if ($value.Length -ge 2) {
        if (($value.StartsWith('"') -and $value.EndsWith('"')) -or
            ($value.StartsWith("'") -and $value.EndsWith("'"))) {
            return $value.Substring(1, $value.Length - 2).Trim()
        }
    }
    return $value
}

function Convert-InlineTools([string]$Value) {
    $value = $Value.Trim()
    if (-not ($value.StartsWith('[') -and $value.EndsWith(']'))) {
        return $null
    }
    $inner = $value.Substring(1, $value.Length - 2).Trim()
    if ($inner.Length -eq 0) {
        return @()
    }

    $items = New-Object System.Collections.Generic.List[string]
    foreach ($part in ($inner -split ',')) {
        $item = Get-ScalarValue $part.Trim()
        if ([string]::IsNullOrWhiteSpace($item)) {
            return $null
        }
        $items.Add($item) | Out-Null
    }
    return $items.ToArray()
}

function Test-StringArrayEqual([string[]]$Actual, [string[]]$Expected) {
    if ($null -eq $Actual -or $Actual.Count -ne $Expected.Count) {
        return $false
    }
    for ($i = 0; $i -lt $Expected.Count; $i++) {
        if ($Actual[$i] -ne $Expected[$i]) {
            return $false
        }
    }
    return $true
}

$agentSpecs = @(
    @{
        Relative = '.github/agents/planning.agent.md'
        Name = 'planning'
        Tools = @('read','search')
        RequiredSkills = @(
            '.github/skills/clean-architecture-development/SKILL.md',
            '.github/skills/ef-core-sql-server/SKILL.md',
            '.github/skills/business-requirements-adr-compliance/SKILL.md',
            '.github/skills/testing-and-verification/SKILL.md'
        )
    },
    @{
        Relative = '.github/agents/implementation.agent.md'
        Name = 'implementation'
        Tools = @('read','search','edit','execute')
        RequiredSkills = @(
            '.github/skills/clean-architecture-development/SKILL.md',
            '.github/skills/ef-core-sql-server/SKILL.md',
            '.github/skills/business-requirements-adr-compliance/SKILL.md',
            '.github/skills/testing-and-verification/SKILL.md'
        )
    },
    @{
        Relative = '.github/agents/code-review.agent.md'
        Name = 'code-review'
        Tools = @('read','search')
        RequiredSkills = @(
            '.github/skills/clean-architecture-development/SKILL.md',
            '.github/skills/ef-core-sql-server/SKILL.md',
            '.github/skills/business-requirements-adr-compliance/SKILL.md',
            '.github/skills/testing-and-verification/SKILL.md'
        )
    }
)

foreach ($spec in $agentSpecs) {
    $path = Join-RepositoryPath $root $spec.Relative
    $text = Get-TextFile $path $spec.Relative
    if ($null -eq $text) {
        continue
    }

    $frontmatter = Get-BoundedFrontmatter $text $spec.Relative
    if ($null -eq $frontmatter) {
        continue
    }

    $fields = $frontmatter.Fields
    if (-not $fields.ContainsKey('name')) {
        Add-Failure ("$($spec.Relative): missing frontmatter field 'name'.")
    }
    elseif ((Get-ScalarValue ([string]$fields['name'])) -ne $spec.Name) {
        Add-Failure ("$($spec.Relative): frontmatter name must be '$($spec.Name)'.")
    }

    if (-not $fields.ContainsKey('description') -or [string]::IsNullOrWhiteSpace((Get-ScalarValue ([string]$fields['description'])))) {
        Add-Failure ("$($spec.Relative): missing or empty frontmatter field 'description'.")
    }

    if (-not $fields.ContainsKey('target')) {
        Add-Failure ("$($spec.Relative): missing frontmatter field 'target'.")
    }
    elseif ((Get-ScalarValue ([string]$fields['target'])) -ne 'vscode') {
        Add-Failure ("$($spec.Relative): frontmatter target must be 'vscode'.")
    }

    if (-not $fields.ContainsKey('tools')) {
        Add-Failure ("$($spec.Relative): missing frontmatter field 'tools'.")
    }
    else {
        $actualTools = Convert-InlineTools ([string]$fields['tools'])
        if ($null -eq $actualTools) {
            Add-Failure ("$($spec.Relative): 'tools' must be an inline array.")
        }
        elseif (-not (Test-StringArrayEqual $actualTools $spec.Tools)) {
            Add-Failure ("$($spec.Relative): tools must be exactly [$([string]::Join(',', $spec.Tools))].")
        }
    }

    if ([string]::IsNullOrWhiteSpace([string]$frontmatter.Body)) {
        Add-Failure ("$($spec.Relative): Markdown body is empty.")
    }
    elseif (-not ([string]$frontmatter.Body -match '(?m)^#')) {
        Add-Failure ("$($spec.Relative): Markdown body must contain a heading.")
    }
}

$skillSpecs = @(
    @{ Relative = '.github/skills/clean-architecture-development/SKILL.md'; Name = 'clean-architecture-development' },
    @{ Relative = '.github/skills/ef-core-sql-server/SKILL.md'; Name = 'ef-core-sql-server' },
    @{ Relative = '.github/skills/business-requirements-adr-compliance/SKILL.md'; Name = 'business-requirements-adr-compliance' },
    @{ Relative = '.github/skills/testing-and-verification/SKILL.md'; Name = 'testing-and-verification' }
)

foreach ($spec in $skillSpecs) {
    $path = Join-RepositoryPath $root $spec.Relative
    $text = Get-TextFile $path $spec.Relative
    if ($null -eq $text) {
        continue
    }

    $frontmatter = Get-BoundedFrontmatter $text $spec.Relative
    if ($null -eq $frontmatter) {
        continue
    }

    $fields = $frontmatter.Fields
    if (-not $fields.ContainsKey('name')) {
        Add-Failure ("$($spec.Relative): missing frontmatter field 'name'.")
    }
    elseif ((Get-ScalarValue ([string]$fields['name'])) -ne $spec.Name) {
        Add-Failure ("$($spec.Relative): frontmatter name must be '$($spec.Name)'.")
    }

    if (-not $fields.ContainsKey('description') -or [string]::IsNullOrWhiteSpace((Get-ScalarValue ([string]$fields['description'])))) {
        Add-Failure ("$($spec.Relative): missing or empty frontmatter field 'description'.")
    }

    if ([string]::IsNullOrWhiteSpace([string]$frontmatter.Body)) {
        Add-Failure ("$($spec.Relative): Markdown body is empty.")
    }
}

foreach ($agentSpec in $agentSpecs) {
    $path = Join-RepositoryPath $root $agentSpec.Relative
    $text = Get-TextFile $path $agentSpec.Relative
    if ($null -eq $text) {
        continue
    }
    foreach ($skillPath in $agentSpec.RequiredSkills) {
        if ($text.IndexOf($skillPath, [StringComparison]::OrdinalIgnoreCase) -lt 0) {
            Add-Failure ("$($agentSpec.Relative): required skill reference missing: $skillPath")
        }
    }
}

$instructionsRelativePath = '.github/copilot-instructions.md'
$instructionsPath = Join-RepositoryPath $root $instructionsRelativePath
$instructionsText = Get-TextFile $instructionsPath $instructionsRelativePath
if ($null -ne $instructionsText) {
    $instructionMatches = [regex]::Matches(
        $instructionsText,
        '\.github/skills/[A-Za-z0-9_-]+/SKILL\.md'
    )
    foreach ($instructionMatch in $instructionMatches) {
        $relativeSkillPath = $instructionMatch.Value
        $skillPath = Join-RepositoryPath $root $relativeSkillPath
        if (-not [IO.File]::Exists($skillPath)) {
            Add-Failure ("`.github/copilot-instructions.md`: referenced skill file missing: $($instructionMatch.Value)")
        }
    }
}

$adrPaths = @(
    'docs/Decisions/ADR-001-store-ownership.md',
    'docs/Decisions/ADR-002-multi-store-order-architecture.md',
    'docs/Decisions/ADR-003-inventory-and-stock-management.md'
)

foreach ($relative in $adrPaths) {
    $path = Join-RepositoryPath $root $relative
    $text = Get-TextFile $path $relative
    if ($null -eq $text) {
        continue
    }
    if ([string]::IsNullOrWhiteSpace($text)) {
        Add-Failure ("$relative`: ADR document is empty.")
        continue
    }
    if (-not ($text -match '(?m)^#\s+\S')) {
        Add-Failure ("$relative`: ADR document must contain a Markdown title.")
    }

    $acceptedStatus = (
        ($text -match '(?m)^-\s*\*\*Status:\*\*\s*Accepted\s*$') -or
        ($text -match '(?m)^Status:\s*Accepted\s*$')
    )
    if (-not $acceptedStatus) {
        Add-Failure ("$relative`: Status must be 'Accepted'.")
    }
}

$requiredDocs = @(
    'docs/01-business-requirements.md',
    'docs/02-system-architecture.md',
    'docs/03-database-design.md',
    'docs/04-coding-standards.md',
    'docs/05-development-workflow.md'
)

foreach ($relative in $requiredDocs) {
    $path = Join-RepositoryPath $root $relative
    $text = Get-TextFile $path $relative
    if ($null -eq $text) {
        continue
    }
    if ([string]::IsNullOrWhiteSpace($text)) {
        if ($relative -match 'docs/0[345]-') {
            Add-Warning ("$relative is empty.")
        }
        else {
            Add-Warning ("$relative is empty.")
        }
    }
}

foreach ($relative in @('src', 'tests')) {
    $path = Join-RepositoryPath $root $relative
    if ([IO.Directory]::Exists($path)) {
        $entries = @(Get-ChildItem -LiteralPath $path -Force -ErrorAction Stop)
        if ($entries.Count -eq 0) {
            Add-Information ("$relative is empty; application/test project artifacts are unavailable.")
        }
    }
}

Write-Output 'Marketplace Harness Validation'
Write-Output 'Scope: Structural Harness/document validation'
Write-Output ''

foreach ($failure in $failures) {
    Write-Output "[FAIL] $failure"
}
foreach ($warning in $warnings) {
    Write-Output "[WARN] $warning"
}
foreach ($item in $information) {
    Write-Output "[INFO] $item"
}

Write-Output ''
Write-Output ("Failures: {0}" -f $failures.Count)
Write-Output ("Warnings: {0}" -f $warnings.Count)
Write-Output ("Informational: {0}" -f $information.Count)

if ($failures.Count -gt 0) {
    Write-Output 'Overall: Failed'
    exit 1
}
if ($warnings.Count -gt 0) {
    Write-Output 'Overall: Pass with warnings (not unconditional pass)'
    exit 2
}

Write-Output 'Overall: Clean pass'
exit 0
