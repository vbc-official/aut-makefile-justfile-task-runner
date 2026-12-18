<#
.SYNOPSIS
PowerShell runner for standalone skill repository aut-makefile-justfile-task-runner.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/aut-makefile-justfile-task-runner'
)

$ErrorActionPreference = 'Stop'
$SkillId = '249'
$SkillSlug = 'aut-makefile-justfile-task-runner'
$RepoUrl = 'https://github.com/vbc-official/aut-makefile-justfile-task-runner.git'

$RequiredInputs = @(
    @{ Field = 'Runner Choice'; Detail = '`justfile` (`just`), GNU `Makefile`, or both (a `Makefile` shim or primary `justfile`).' },
    @{ Field = 'Target Operating Systems'; Detail = 'Linux/macOS only, or Windows PowerShell + Linux/macOS cross-platform support.' },
    @{ Field = 'Standard Project Verbs'; Detail = 'Required commands (`setup`, `dev`, `lint`, `fmt`, `test`, `build`, `clean`, `deploy`).' },
    @{ Field = 'Environment Loading'; Detail = 'Whether `.env` should be loaded automatically (`set dotenv-load` in justfile) and required tool checks.' }
)
$Checklist = @(
    'Clean `justfile` or `Makefile` with self-documenting `help` default target.',
    'All non-file targets declared `.PHONY` (Makefile) and strict shell flags enabled.',
    'Consistent project verbs (`setup`, `dev`, `lint`, `test`, `build`, `clean`).',
    'Verified execution of `help`, `lint`, and `test` targets.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Standardizing Project Commands with Justfile and Makefile Targets'
            Category = 'Workflow Automation & Scripting'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
