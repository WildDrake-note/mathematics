[CmdletBinding()]
param(
    [switch]$PrintGeneratedBlock,
    [switch]$WriteLedger,
    [switch]$SkipExternalProjection,
    [switch]$HistoricalAsOf
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch {}

$root = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$manifestPath = Join-Path $root 'metadata\research-cards.json'
$ledgerPath = Join-Path $root 'RESEARCH_CARDS.md'
$strictUtf8 = New-Object System.Text.UTF8Encoding($false, $true)
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$errors = New-Object System.Collections.ArrayList

function Add-Error([string]$Code, [string]$Message) {
    [void]$errors.Add(('[{0}] {1}' -f $Code, $Message))
}

function Stop-IfErrors {
    if ($errors.Count -gt 0) {
        foreach ($message in $errors) { Write-Host ('[ERROR] {0}' -f $message) }
        Write-Host ('Research-card validation failed: error={0}' -f $errors.Count)
        exit 1
    }
}

function Read-StrictUtf8Text([string]$Path, [string]$DisplayPath) {
    try { return [System.IO.File]::ReadAllText($Path, $strictUtf8) }
    catch { Add-Error 'UTF8_INVALID' ('Cannot read {0} as strict UTF-8: {1}' -f $DisplayPath, $_.Exception.Message); return $null }
}

function Has-Property($Object, [string]$Name) {
    return $null -ne $Object -and @($Object.PSObject.Properties.Name) -ccontains $Name
}

function Test-JsonInteger($Value) {
    if ($null -eq $Value) { return $false }
    $isIntegerType = $Value -is [sbyte] -or $Value -is [byte] -or
        $Value -is [int16] -or $Value -is [uint16] -or
        $Value -is [int32] -or $Value -is [uint32] -or
        $Value -is [int64] -or $Value -is [uint64]
    if (-not $isIntegerType) { return $false }
    if ($Value -is [uint64]) { return $Value -le [uint64][int]::MaxValue }
    $number = [int64]$Value
    return $number -ge [int]::MinValue -and $number -le [int]::MaxValue
}

function Test-DuplicateJsonKeys([string]$Text, [string]$DisplayPath) {
    $frames = New-Object System.Collections.ArrayList
    for ($index = 0; $index -lt $Text.Length; $index++) {
        $character = $Text[$index]
        if ($character -eq '"') {
            $start = $index
            $index++
            while ($index -lt $Text.Length) {
                if ($Text[$index] -eq '\') { $index += 2; continue }
                if ($Text[$index] -eq '"') { break }
                $index++
            }
            if ($index -ge $Text.Length) { return }
            $lookAhead = $index + 1
            while ($lookAhead -lt $Text.Length -and [char]::IsWhiteSpace($Text[$lookAhead])) { $lookAhead++ }
            if ($lookAhead -lt $Text.Length -and $Text[$lookAhead] -eq ':' -and $frames.Count -gt 0) {
                $frame = $frames[$frames.Count - 1]
                if ($frame.Type -eq 'object') {
                    try {
                        $name = [string]($Text.Substring($start, $index - $start + 1) | ConvertFrom-Json)
                        if (-not $frame.Keys.Add($name)) { Add-Error 'JSON_DUPLICATE_KEY' ('Duplicate JSON key in {0}: {1}' -f $DisplayPath, $name) }
                    } catch {}
                }
            }
            continue
        }
        if ($character -eq '{') {
            $keys = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
            [void]$frames.Add([pscustomobject]@{ Type = 'object'; Keys = $keys })
            continue
        }
        if ($character -eq '[') { [void]$frames.Add([pscustomobject]@{ Type = 'array'; Keys = $null }); continue }
        if (($character -eq '}' -or $character -eq ']') -and $frames.Count -gt 0) { $frames.RemoveAt($frames.Count - 1) }
    }
}

function ConvertFrom-StrictJson([string]$Text, [string]$DisplayPath) {
    Test-DuplicateJsonKeys $Text $DisplayPath
    try { return ($Text | ConvertFrom-Json) }
    catch { Add-Error 'JSON_INVALID' ('Cannot parse {0}: {1}' -f $DisplayPath, $_.Exception.Message); return $null }
}

function Add-Code($Codes, [string]$Code) {
    if (-not $Codes.Contains($Code)) { [void]$Codes.Add($Code) }
}

function Test-ShapeCode($Object, [string[]]$Required, [string[]]$Optional, $Codes) {
    if ($null -eq $Object -or -not ($Object -is [System.Management.Automation.PSCustomObject])) {
        Add-Code $Codes 'SHAPE_INVALID'
        return $false
    }
    $valid = $true
    $names = @($Object.PSObject.Properties.Name)
    foreach ($name in $Required) {
        if (-not ($names -ccontains $name)) { Add-Code $Codes 'SHAPE_REQUIRED'; $valid = $false }
    }
    foreach ($name in $names) {
        if (-not (@($Required + $Optional) -ccontains $name)) { Add-Code $Codes 'SHAPE_UNKNOWN'; $valid = $false }
    }
    return $valid
}

function Test-Text($Value) {
    return $Value -is [string] -and -not [string]::IsNullOrWhiteSpace([string]$Value)
}

function Get-DateValue($Value, $Codes) {
    if (-not ($Value -is [string]) -or [string]$Value -cnotmatch '^\d{4}-\d{2}-\d{2}$') {
        Add-Code $Codes 'DATE_INVALID'
        return $null
    }
    $parsed = [datetime]::MinValue
    if (-not [datetime]::TryParseExact([string]$Value, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$parsed)) {
        Add-Code $Codes 'DATE_INVALID'
        return $null
    }
    return $parsed.Date
}

function Test-StringArray($Value, [bool]$AllowEmpty, $Codes) {
    if (-not ($Value -is [System.Array])) { Add-Code $Codes 'ARRAY_INVALID'; return $false }
    if (-not $AllowEmpty -and $Value.Count -eq 0) { Add-Code $Codes 'ARRAY_EMPTY'; return $false }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($entry in @($Value)) {
        if (-not (Test-Text $entry)) { Add-Code $Codes 'ARRAY_ITEM_INVALID'; continue }
        if (-not $seen.Add([string]$entry)) { Add-Code $Codes 'ARRAY_ITEM_DUPLICATE' }
    }
    return $true
}

function Test-Core($Data) {
    $codes = New-Object System.Collections.ArrayList
    $mscMajors = @('00','01','03','05','06','08','11','12','13','14','15','16','17','18','19','20','22','26','28','30','31','32','33','34','35','37','39','40','41','42','43','44','45','46','47','49','51','52','53','54','55','57','58','60','62','65','68','70','74','76','78','80','81','82','83','85','86','90','91','92','93','94','97')
    $rootFields = @('schemaVersion','asOf','ledgerPath','protocolTaskId','policy','searchProfiles','searchRuns','cards','fixtures')
    if (-not (Test-ShapeCode $Data $rootFields @() $codes)) { return @($codes) }
    if (-not (Test-JsonInteger $Data.schemaVersion) -or [int]$Data.schemaVersion -ne 1) { Add-Code $codes 'SCHEMA_VERSION' }
    if ([string]$Data.ledgerPath -cne 'RESEARCH_CARDS.md' -or [string]$Data.protocolTaskId -cne 'RES-001') { Add-Code $codes 'ROOT_CONSTANT' }
    $asOf = Get-DateValue $Data.asOf $codes

    $policyFields = @('mscEdition','fastMaxDays','fieldMaxDays','cardIdPattern','verifiedDecision','coverageEligibleState','workflowStates','candidateDecisions','publicationStates','peerReviewStates','monitoringKinds','integrityOutcomes','negativeHitImpacts','mscSubclassValidation')
    if (Test-ShapeCode $Data.policy $policyFields @() $codes) {
        if ([string]$Data.policy.mscEdition -cne 'MSC2020' -or -not (Test-JsonInteger $Data.policy.fastMaxDays) -or [int]$Data.policy.fastMaxDays -ne 90 -or -not (Test-JsonInteger $Data.policy.fieldMaxDays) -or [int]$Data.policy.fieldMaxDays -ne 365) { Add-Code $codes 'POLICY_CONSTANT' }
        if ([string]$Data.policy.cardIdPattern -cne '^RF-[0-9]{2}-[0-9]{3}$' -or [string]$Data.policy.verifiedDecision -cne 'adopt' -or [string]$Data.policy.coverageEligibleState -cne 'verified') { Add-Code $codes 'POLICY_CONSTANT' }
        if ((@($Data.policy.workflowStates) -join ',') -cne 'candidate,investigating,verified,hold,retracted,retired') { Add-Code $codes 'POLICY_ENUM' }
        if ((@($Data.policy.candidateDecisions) -join ',') -cne 'adopt,defer,reject') { Add-Code $codes 'POLICY_ENUM' }
        if ((@($Data.policy.publicationStates) -join ',') -cne 'preprint-only,accepted-manuscript,version-of-record') { Add-Code $codes 'POLICY_ENUM' }
        if ((@($Data.policy.peerReviewStates) -join ',') -cne 'not-peer-reviewed,accepted,peer-reviewed,unknown') { Add-Code $codes 'POLICY_ENUM' }
        if ((@($Data.policy.monitoringKinds) -join ',') -cne 'fast,field') { Add-Code $codes 'POLICY_ENUM' }
        if ((@($Data.policy.integrityOutcomes) -join ',') -cne 'clear-within-recorded-scope,resolved-non-adverse-hits,blocked') { Add-Code $codes 'POLICY_ENUM' }
        if ((@($Data.policy.negativeHitImpacts) -join ',') -cne 'adverse,non-adverse') { Add-Code $codes 'POLICY_ENUM' }
        if ([string]$Data.policy.mscSubclassValidation -cne 'pattern-and-major-only') { Add-Code $codes 'POLICY_CONSTANT' }
    }

    if (-not ($Data.searchProfiles -is [System.Array]) -or $Data.searchProfiles.Count -ne 63) { Add-Code $codes 'PROFILE_COUNT' }
    else {
        $profileIds = @{}
        for ($index = 0; $index -lt $Data.searchProfiles.Count; $index++) {
            $profile = $Data.searchProfiles[$index]
            if (-not (Test-ShapeCode $profile @('id','mscMajor','logicalTemplate','routes','crosswalkRequired') @() $codes)) { continue }
            if ([string]$profile.mscMajor -cne $mscMajors[$index] -or [string]$profile.id -cne ('MSC-' + $mscMajors[$index])) { Add-Code $codes 'PROFILE_ORDER' }
            if ($profileIds.ContainsKey([string]$profile.id)) { Add-Code $codes 'PROFILE_DUPLICATE' } else { $profileIds[[string]$profile.id] = $true }
            $expectedTemplate = 'MSC={0}-XX AND ({{objects}}) AND ({{properties}})' -f $profile.mscMajor
            if ([string]$profile.logicalTemplate -cne $expectedTemplate) { Add-Code $codes 'PROFILE_TEMPLATE' }
            if (-not ($profile.routes -is [System.Array]) -or (@($profile.routes) -join ',') -cne 'scholarly-index,preprint' -or -not ($profile.crosswalkRequired -is [bool]) -or $profile.crosswalkRequired -ne $true) { Add-Code $codes 'PROFILE_ROUTE' }
        }
    }

    if (-not ($Data.searchRuns -is [System.Array])) { Add-Code $codes 'SEARCH_RUN_ARRAY'; return @($codes) }
    if (-not ($Data.cards -is [System.Array])) { Add-Code $codes 'CARD_ARRAY'; return @($codes) }
    $runById = @{}
    $negativeByRun = @{}
    foreach ($run in @($Data.searchRuns)) {
        $runFields = @('id','cardId','asOf','window','queryBasis','queries','negativeQueries','candidates')
        if (-not (Test-ShapeCode $run $runFields @() $codes)) { continue }
        if (-not (Test-Text $run.id) -or $runById.ContainsKey([string]$run.id)) { Add-Code $codes 'SEARCH_RUN_DUPLICATE' } else { $runById[[string]$run.id] = $run }
        $runDate = Get-DateValue $run.asOf $codes
        if ($null -ne $runDate -and $null -ne $asOf -and $runDate -gt $asOf) { Add-Code $codes 'DATE_IN_FUTURE' }
        $from = $null
        $through = $null
        if (Test-ShapeCode $run.window @('from','through','basisJa') @() $codes) {
            $from = Get-DateValue $run.window.from $codes
            $through = Get-DateValue $run.window.through $codes
            if ($null -ne $from -and $null -ne $through -and $from -gt $through) { Add-Code $codes 'SEARCH_WINDOW_ORDER' }
            if ($null -ne $through -and $null -ne $runDate -and $through -ne $runDate) { Add-Code $codes 'SEARCH_WINDOW_ASOF' }
            if (-not (Test-Text $run.window.basisJa)) { Add-Code $codes 'TEXT_REQUIRED' }
        }
        $basisFields = @('mscCodes','objects','properties','conditions','theoremNames','synonyms','arxivCategories','crosswalkRationaleJa')
        if (Test-ShapeCode $run.queryBasis $basisFields @() $codes) {
            foreach ($arrayName in @('mscCodes','objects','properties','conditions','theoremNames','synonyms','arxivCategories')) { [void](Test-StringArray $run.queryBasis.$arrayName $false $codes) }
            if (-not (Test-Text $run.queryBasis.crosswalkRationaleJa)) { Add-Code $codes 'TEXT_REQUIRED' }
            foreach ($msc in @($run.queryBasis.mscCodes)) { if ([string]$msc -cnotmatch '^\d{2}[A-Z][0-9]{2}$' -or $mscMajors -cnotcontains ([string]$msc).Substring(0,2)) { Add-Code $codes 'CARD_MSC_UNKNOWN' } }
        }
        if (-not ($run.queries -is [System.Array]) -or $run.queries.Count -lt 4) { Add-Code $codes 'QUERY_ROUTE_COVERAGE' }
        else {
            $queryIds = @{}
            foreach ($query in @($run.queries)) {
                if (-not (Test-ShapeCode $query @('id','route','providerSourceId','logicalExpression','executedExpression','executedOn','resultCount','retrievalStatus','screening') @() $codes)) { continue }
                if ($queryIds.ContainsKey([string]$query.id)) { Add-Code $codes 'QUERY_ID_DUPLICATE' } else { $queryIds[[string]$query.id] = $true }
                if (@('scholarly-index','preprint','publication-status','citation-followup') -cnotcontains [string]$query.route) { Add-Code $codes 'QUERY_ROUTE_INVALID' }
                if (-not (Test-Text $query.providerSourceId) -or -not (Test-Text $query.logicalExpression) -or -not (Test-Text $query.executedExpression)) { Add-Code $codes 'QUERY_EXPRESSION_REQUIRED' }
                $queryDate = Get-DateValue $query.executedOn $codes
                if ($null -ne $queryDate -and $null -ne $asOf -and $queryDate -gt $asOf) { Add-Code $codes 'DATE_IN_FUTURE' }
                if ($null -ne $queryDate -and $null -ne $from -and $queryDate -lt $from) { Add-Code $codes 'QUERY_DATE_OUTSIDE_WINDOW' }
                if ($null -ne $queryDate -and $null -ne $through -and $queryDate -gt $through) { Add-Code $codes 'QUERY_DATE_OUTSIDE_WINDOW' }
                if (-not (Test-ShapeCode $query.screening @('mode','screenedCount','order','cutoffRationaleJa') @() $codes)) { continue }
                if (-not (Test-JsonInteger $query.screening.screenedCount) -or [int]$query.screening.screenedCount -lt 0) { Add-Code $codes 'SCREENING_COUNT_INVALID' }
                if ([string]$query.retrievalStatus -ceq 'counted') {
                    if (-not (Test-JsonInteger $query.resultCount) -or [int]$query.resultCount -lt 0) { Add-Code $codes 'RESULT_COUNT_INVALID' }
                    if ([string]$query.screening.mode -ceq 'all' -and [int]$query.screening.screenedCount -ne [int]$query.resultCount) { Add-Code $codes 'SCREENING_COUNT_MISMATCH' }
                }
                elseif ([string]$query.retrievalStatus -ceq 'not-recorded') {
                    if ($null -ne $query.resultCount -or [string]$query.screening.mode -cne 'identified-candidates') { Add-Code $codes 'UNCOUNTED_QUERY_INVALID' }
                }
                else { Add-Code $codes 'RETRIEVAL_STATUS_INVALID' }
                if (@('all','identified-candidates') -cnotcontains [string]$query.screening.mode -or -not (Test-Text $query.screening.order) -or -not (Test-Text $query.screening.cutoffRationaleJa)) { Add-Code $codes 'SCREENING_MODE_INVALID' }
            }
            $routes = @($run.queries | ForEach-Object { [string]$_.route } | Sort-Object -Unique)
            foreach ($route in @('scholarly-index','preprint','publication-status','citation-followup')) { if ($routes -cnotcontains $route) { Add-Code $codes 'QUERY_ROUTE_COVERAGE' } }
        }
        if (-not ($run.negativeQueries -is [System.Array]) -or $run.negativeQueries.Count -lt 2) { Add-Code $codes 'NEGATIVE_SEARCH_REQUIRED' }
        else {
            $negativeIds = @{}
            foreach ($negative in @($run.negativeQueries)) {
                if (-not (Test-ShapeCode $negative @('id','providerSourceIds','expression','executedOn','resultCount','retrievalStatus','relevantHitCount','outcome','hits','scopeJa','caveatJa') @() $codes)) { continue }
                if ($negativeIds.ContainsKey([string]$negative.id)) { Add-Code $codes 'NEGATIVE_ID_DUPLICATE' } else { $negativeIds[[string]$negative.id] = $negative }
                [void](Test-StringArray $negative.providerSourceIds $false $codes)
                if (-not (Test-Text $negative.expression) -or -not (Test-Text $negative.scopeJa) -or -not (Test-Text $negative.caveatJa)) { Add-Code $codes 'NEGATIVE_SEARCH_REQUIRED' }
                $negativeDate = Get-DateValue $negative.executedOn $codes
                if ($null -ne $negativeDate -and $null -ne $asOf -and $negativeDate -gt $asOf) { Add-Code $codes 'DATE_IN_FUTURE' }
                if ($null -ne $negativeDate -and $null -ne $from -and $negativeDate -lt $from) { Add-Code $codes 'QUERY_DATE_OUTSIDE_WINDOW' }
                if ($null -ne $negativeDate -and $null -ne $through -and $negativeDate -gt $through) { Add-Code $codes 'QUERY_DATE_OUTSIDE_WINDOW' }
                if (-not (Test-JsonInteger $negative.relevantHitCount) -or [int]$negative.relevantHitCount -lt 0) { Add-Code $codes 'NEGATIVE_COUNT_INVALID' }
                if (@('no-relevant-hit','relevant-hit','inconclusive') -cnotcontains [string]$negative.outcome) { Add-Code $codes 'NEGATIVE_OUTCOME_INVALID' }
                if ([int]$negative.relevantHitCount -gt 0 -and [string]$negative.outcome -cne 'relevant-hit') { Add-Code $codes 'NEGATIVE_COUNT_CONFLICT' }
                if ([int]$negative.relevantHitCount -eq 0 -and [string]$negative.outcome -ceq 'relevant-hit') { Add-Code $codes 'NEGATIVE_COUNT_CONFLICT' }
                if ([string]$negative.retrievalStatus -ceq 'counted') {
                    if (-not (Test-JsonInteger $negative.resultCount) -or [int]$negative.resultCount -lt 0) { Add-Code $codes 'RESULT_COUNT_INVALID' }
                }
                elseif ([string]$negative.retrievalStatus -ceq 'not-recorded') {
                    if ($null -ne $negative.resultCount) { Add-Code $codes 'UNCOUNTED_QUERY_INVALID' }
                }
                else { Add-Code $codes 'RETRIEVAL_STATUS_INVALID' }
                if (-not ($negative.hits -is [System.Array]) -or @($negative.hits).Count -ne [int]$negative.relevantHitCount) { Add-Code $codes 'NEGATIVE_HIT_COUNT_MISMATCH' }
                else {
                    $hitIds = @{}
                    foreach ($hit in @($negative.hits)) {
                        if (-not (Test-ShapeCode $hit @('id','sourceId','impact','resolved','findingJa','resolutionJa') @() $codes)) { continue }
                        if (-not (Test-Text $hit.id) -or $hitIds.ContainsKey([string]$hit.id)) { Add-Code $codes 'NEGATIVE_HIT_ID_DUPLICATE' } else { $hitIds[[string]$hit.id] = $true }
                        if (-not (Test-Text $hit.sourceId) -or -not (Test-Text $hit.findingJa) -or -not (Test-Text $hit.resolutionJa)) { Add-Code $codes 'NEGATIVE_HIT_FIELD_REQUIRED' }
                        if (@($Data.policy.negativeHitImpacts) -cnotcontains [string]$hit.impact) { Add-Code $codes 'NEGATIVE_HIT_IMPACT_INVALID' }
                        if (-not ($hit.resolved -is [bool])) { Add-Code $codes 'NEGATIVE_HIT_RESOLUTION_INVALID' }
                    }
                }
            }
            $negativeByRun[[string]$run.id] = $negativeIds
        }
        if (-not ($run.candidates -is [System.Array]) -or $run.candidates.Count -eq 0) { Add-Code $codes 'CANDIDATE_REQUIRED' }
        else {
            foreach ($candidate in @($run.candidates)) {
                if (-not (Test-ShapeCode $candidate @('identifier','decision','reasonCodes','noteJa') @() $codes)) { continue }
                if (@($Data.policy.candidateDecisions) -cnotcontains [string]$candidate.decision) { Add-Code $codes 'CANDIDATE_DECISION_INVALID' }
                [void](Test-StringArray $candidate.reasonCodes $false $codes)
                if (-not (Test-Text $candidate.identifier) -or -not (Test-Text $candidate.noteJa)) { Add-Code $codes 'TEXT_REQUIRED' }
            }
        }
    }

    $cardById = @{}
    $doiSet = @{}
    $preprintSet = @{}
    foreach ($card in @($Data.cards)) {
        $cardFields = @('id','backlogId','workflowState','decision','titleJa','classification','questionJa','claim','publication','confirmationRoutes','integrity','searchRunIds','sourceIds','prerequisites','monitoring','limitationsJa')
        if (-not (Test-ShapeCode $card $cardFields @() $codes)) { continue }
        if ([string]$card.id -cnotmatch [string]$Data.policy.cardIdPattern) { Add-Code $codes 'CARD_ID_INVALID' }
        if ($cardById.ContainsKey([string]$card.id)) { Add-Code $codes 'CARD_ID_DUPLICATE' } else { $cardById[[string]$card.id] = $card }
        if ([string]$card.backlogId -cnotmatch '^RES-[0-9]{3}$') { Add-Code $codes 'BACKLOG_ID_INVALID' }
        if (@($Data.policy.workflowStates) -cnotcontains [string]$card.workflowState -or @($Data.policy.candidateDecisions) -cnotcontains [string]$card.decision) { Add-Code $codes 'CARD_STATE_INVALID' }
        if ([string]$card.workflowState -ceq 'verified' -and [string]$card.decision -cne 'adopt') { Add-Code $codes 'VERIFIED_DECISION_CONFLICT' }
        $isVerifiedAdopt = [string]$card.workflowState -ceq 'verified' -and [string]$card.decision -ceq 'adopt'
        if (-not (Test-Text $card.titleJa) -or -not (Test-Text $card.questionJa) -or -not (Test-Text $card.limitationsJa)) { Add-Code $codes 'TEXT_REQUIRED' }

        if (Test-ShapeCode $card.classification @('primaryMsc','secondaryMsc','coverageMscMajors','metadataCaveatJa','keywordsOriginal') @() $codes) {
            if ([string]$card.classification.primaryMsc -cnotmatch '^\d{2}[A-Z][0-9]{2}$' -or $mscMajors -cnotcontains ([string]$card.classification.primaryMsc).Substring(0,2)) { Add-Code $codes 'CARD_MSC_UNKNOWN' }
            [void](Test-StringArray $card.classification.secondaryMsc $true $codes)
            [void](Test-StringArray $card.classification.coverageMscMajors $true $codes)
            [void](Test-StringArray $card.classification.keywordsOriginal $false $codes)
            if (-not (Test-Text $card.classification.metadataCaveatJa)) { Add-Code $codes 'CLASSIFICATION_CAVEAT_REQUIRED' }
            foreach ($msc in @($card.classification.secondaryMsc)) { if ([string]$msc -cnotmatch '^\d{2}[A-Z][0-9]{2}$' -or $mscMajors -cnotcontains ([string]$msc).Substring(0,2)) { Add-Code $codes 'CARD_MSC_UNKNOWN' } }
            $primaryMajor = if ([string]$card.classification.primaryMsc -cmatch '^\d{2}') { ([string]$card.classification.primaryMsc).Substring(0,2) } else { '' }
            if ($isVerifiedAdopt) {
                if ((@($card.classification.coverageMscMajors) -join ',') -cne $primaryMajor) { Add-Code $codes 'COVERAGE_PRIMARY_ONLY' }
            }
            elseif (@($card.classification.coverageMscMajors).Count -gt 0) { Add-Code $codes 'COVERAGE_STATE_CONFLICT' }
        }

        $claimFields = @('primarySourceId','locator','objectsJa','quantifiersJa','assumptionsJa','conclusionJa','exceptionsJa','priorDifferenceJa','proofCoverage','proofOutlineJa','remainingUncertaintyJa')
        if ($null -eq $card.claim) {
            if ($isVerifiedAdopt) { Add-Code $codes 'CLAIM_REQUIRED' }
        }
        elseif (Test-ShapeCode $card.claim $claimFields @() $codes) {
            if (-not (Test-ShapeCode $card.claim.locator @('section','theorem','pages') @() $codes)) { Add-Code $codes 'CLAIM_LOCATOR_REQUIRED' }
            elseif (-not (Test-Text $card.claim.locator.section) -or -not (Test-Text $card.claim.locator.theorem) -or -not (Test-Text $card.claim.locator.pages)) { Add-Code $codes 'CLAIM_LOCATOR_REQUIRED' }
            foreach ($name in @('primarySourceId','objectsJa','quantifiersJa','conclusionJa','priorDifferenceJa','proofCoverage','proofOutlineJa','remainingUncertaintyJa')) { if (-not (Test-Text $card.claim.$name)) { Add-Code $codes 'CLAIM_FIELD_REQUIRED' } }
            [void](Test-StringArray $card.claim.assumptionsJa $false $codes)
            [void](Test-StringArray $card.claim.exceptionsJa $false $codes)
        }

        $acceptedDate = $null
        $firstPosted = $null
        $versionPosted = $null
        $correspondenceDate = $null
        if ($null -eq $card.publication) {
            if ($isVerifiedAdopt) { Add-Code $codes 'PUBLICATION_REQUIRED' }
        }
        elseif (Test-ShapeCode $card.publication @('state','peerReviewStatus','versionOfRecord','preprint','versionCorrespondence') @() $codes) {
            if (@($Data.policy.publicationStates) -cnotcontains [string]$card.publication.state -or @($Data.policy.peerReviewStates) -cnotcontains [string]$card.publication.peerReviewStatus) { Add-Code $codes 'PUBLICATION_STATE_INVALID' }
            if ([string]$card.publication.state -ceq 'preprint-only' -and [string]$card.publication.peerReviewStatus -cne 'not-peer-reviewed') { Add-Code $codes 'PUBLICATION_STATE_CONFLICT' }
            if ([string]$card.publication.state -ceq 'accepted-manuscript' -and @('accepted','peer-reviewed') -cnotcontains [string]$card.publication.peerReviewStatus) { Add-Code $codes 'PUBLICATION_STATE_CONFLICT' }
            if ([string]$card.publication.state -ceq 'version-of-record') {
                if (-not (Test-ShapeCode $card.publication.versionOfRecord @('sourceId','doi','publicationYear','acceptedOn') @() $codes)) { Add-Code $codes 'VOR_DOI_REQUIRED' }
                else {
                    if ([string]$card.publication.versionOfRecord.doi -cnotmatch '^10\.[0-9]{4,9}/\S+$') { Add-Code $codes 'VOR_DOI_REQUIRED' }
                    if (-not (Test-JsonInteger $card.publication.versionOfRecord.publicationYear) -or [int]$card.publication.versionOfRecord.publicationYear -lt 1600) { Add-Code $codes 'PUBLICATION_YEAR_INVALID' }
                    elseif ($null -ne $asOf -and [int]$card.publication.versionOfRecord.publicationYear -gt $asOf.Year) { Add-Code $codes 'DATE_IN_FUTURE' }
                    if ($doiSet.ContainsKey(([string]$card.publication.versionOfRecord.doi).ToLowerInvariant())) { Add-Code $codes 'DOI_DUPLICATE' } else { $doiSet[([string]$card.publication.versionOfRecord.doi).ToLowerInvariant()] = $true }
                    $acceptedDate = Get-DateValue $card.publication.versionOfRecord.acceptedOn $codes
                    if ($null -ne $acceptedDate -and $null -ne $asOf -and $acceptedDate -gt $asOf) { Add-Code $codes 'DATE_IN_FUTURE' }
                    if ($null -ne $acceptedDate -and (Test-JsonInteger $card.publication.versionOfRecord.publicationYear) -and $acceptedDate.Year -gt [int]$card.publication.versionOfRecord.publicationYear) { Add-Code $codes 'PUBLICATION_DATE_ORDER' }
                }
                if ([string]$card.publication.peerReviewStatus -cne 'peer-reviewed') { Add-Code $codes 'PUBLICATION_STATE_CONFLICT' }
            }
            elseif ($null -ne $card.publication.versionOfRecord) { Add-Code $codes 'PUBLICATION_STATE_CONFLICT' }
            if ($null -ne $card.publication.preprint) {
                if (Test-ShapeCode $card.publication.preprint @('sourceId','identifier','firstPostedOn','versionPostedOn') @() $codes) {
                    if ([string]$card.publication.preprint.identifier -cnotmatch '^arXiv:[0-9]{4}\.[0-9]{4,5}v[1-9][0-9]*$') { Add-Code $codes 'PREPRINT_VERSION_REQUIRED' }
                    if ($preprintSet.ContainsKey([string]$card.publication.preprint.identifier)) { Add-Code $codes 'PREPRINT_DUPLICATE' } else { $preprintSet[[string]$card.publication.preprint.identifier] = $true }
                    $firstPosted = Get-DateValue $card.publication.preprint.firstPostedOn $codes
                    $versionPosted = Get-DateValue $card.publication.preprint.versionPostedOn $codes
                    if ($null -ne $firstPosted -and $null -ne $versionPosted -and $firstPosted -gt $versionPosted) { Add-Code $codes 'PREPRINT_DATE_ORDER' }
                    foreach ($date in @($firstPosted,$versionPosted)) { if ($null -ne $date -and $null -ne $asOf -and $date -gt $asOf) { Add-Code $codes 'DATE_IN_FUTURE' } }
                }
            }
            elseif ([string]$card.publication.state -ceq 'preprint-only') { Add-Code $codes 'PREPRINT_VERSION_REQUIRED' }
            if ($null -ne $card.publication.versionOfRecord -and $null -ne $card.publication.preprint) {
                if (-not (Test-ShapeCode $card.publication.versionCorrespondence @('status','checkedOn','summaryJa') @() $codes)) { Add-Code $codes 'VERSION_CORRESPONDENCE_REQUIRED' }
                else {
                    $correspondenceDate = Get-DateValue $card.publication.versionCorrespondence.checkedOn $codes
                    if ($null -ne $correspondenceDate -and $null -ne $asOf -and $correspondenceDate -gt $asOf) { Add-Code $codes 'DATE_IN_FUTURE' }
                    if (-not (Test-Text $card.publication.versionCorrespondence.status) -or -not (Test-Text $card.publication.versionCorrespondence.summaryJa)) { Add-Code $codes 'VERSION_CORRESPONDENCE_REQUIRED' }
                }
            }
            elseif ($null -ne $card.publication.versionCorrespondence) { Add-Code $codes 'VERSION_CORRESPONDENCE_REQUIRED' }
            if ($null -ne $correspondenceDate) {
                if ($null -ne $acceptedDate -and $correspondenceDate -lt $acceptedDate) { Add-Code $codes 'VERSION_CORRESPONDENCE_DATE_ORDER' }
                if ($null -ne $versionPosted -and $correspondenceDate -lt $versionPosted) { Add-Code $codes 'VERSION_CORRESPONDENCE_DATE_ORDER' }
            }
        }

        if (-not ($card.confirmationRoutes -is [System.Array]) -or ($isVerifiedAdopt -and $card.confirmationRoutes.Count -lt 2)) { if ($isVerifiedAdopt) { Add-Code $codes 'CONFIRMATION_TWO_ROUTES_REQUIRED' } }
        else {
            $primaryRoutes = @($card.confirmationRoutes | Where-Object { [string]$_.kind -ceq 'primary-content' })
            $independentRoutes = @($card.confirmationRoutes | Where-Object { [string]$_.kind -ceq 'independent-positioning' })
            $routeIds = @{}
            foreach ($route in @($card.confirmationRoutes)) {
                if (-not (Test-ShapeCode $route @('id','kind','sourceId','checkedOn','locator','independentOfPrimary','independenceBasisJa','findingJa') @() $codes)) { continue }
                if (-not (Test-Text $route.id) -or $routeIds.ContainsKey([string]$route.id)) { Add-Code $codes 'CONFIRMATION_ID_DUPLICATE' } else { $routeIds[[string]$route.id] = $true }
                if (@('primary-content','independent-positioning') -cnotcontains [string]$route.kind) { Add-Code $codes 'CONFIRMATION_KIND_INVALID' }
                $routeDate = Get-DateValue $route.checkedOn $codes
                if ($null -ne $routeDate -and $null -ne $asOf -and $routeDate -gt $asOf) { Add-Code $codes 'DATE_IN_FUTURE' }
                if ([string]$route.kind -ceq 'primary-content' -and $null -ne $routeDate) {
                    if ($null -ne $acceptedDate -and $null -ne $card.publication.versionOfRecord -and [string]$route.sourceId -ceq [string]$card.publication.versionOfRecord.sourceId -and $routeDate -lt $acceptedDate) { Add-Code $codes 'CONFIRMATION_DATE_ORDER' }
                    if ($null -ne $versionPosted -and $null -ne $card.publication.preprint -and [string]$route.sourceId -ceq [string]$card.publication.preprint.sourceId -and $routeDate -lt $versionPosted) { Add-Code $codes 'CONFIRMATION_DATE_ORDER' }
                }
                foreach ($name in @('id','sourceId','locator','independenceBasisJa','findingJa')) { if (-not (Test-Text $route.$name)) { Add-Code $codes 'CONFIRMATION_FIELD_REQUIRED' } }
                if (-not ($route.independentOfPrimary -is [bool])) { Add-Code $codes 'CONFIRMATION_INDEPENDENCE_INVALID' }
                elseif ([string]$route.kind -ceq 'primary-content' -and $route.independentOfPrimary -ne $false) { Add-Code $codes 'CONFIRMATION_INDEPENDENCE_INVALID' }
                elseif ([string]$route.kind -ceq 'independent-positioning' -and ($route.independentOfPrimary -ne $true -or [string]$route.sourceId -ceq [string]$card.claim.primarySourceId)) { Add-Code $codes 'CONFIRMATION_NOT_INDEPENDENT' }
            }
            if ($isVerifiedAdopt -and ($primaryRoutes.Count -ne 1 -or $independentRoutes.Count -lt 1)) { Add-Code $codes 'CONFIRMATION_TWO_ROUTES_REQUIRED' }
            if ($primaryRoutes.Count -eq 1 -and [string]$primaryRoutes[0].sourceId -cne [string]$card.claim.primarySourceId) { Add-Code $codes 'PRIMARY_ROUTE_MISMATCH' }
        }

        if ($null -eq $card.integrity) {
            if ($isVerifiedAdopt) { Add-Code $codes 'INTEGRITY_GATE' }
        }
        elseif (Test-ShapeCode $card.integrity @('checkedOn','publisherRecordChecked','doiMetadataChecked','preprintHistoryChecked','mathReviewMetadataChecked','negativeQueryIds','correctionSourceIds','retractionSourceIds','outcome','noteJa') @() $codes) {
            $integrityDate = Get-DateValue $card.integrity.checkedOn $codes
            if ($null -ne $integrityDate -and $null -ne $asOf -and $integrityDate -gt $asOf) { Add-Code $codes 'DATE_IN_FUTURE' }
            if (@($Data.policy.integrityOutcomes) -cnotcontains [string]$card.integrity.outcome -or -not (Test-Text $card.integrity.noteJa)) { Add-Code $codes 'INTEGRITY_OUTCOME_INVALID' }
            if ($isVerifiedAdopt) {
                if ([string]$card.publication.state -ceq 'version-of-record') { foreach ($name in @('publisherRecordChecked','doiMetadataChecked')) { if ($card.integrity.$name -ne $true) { Add-Code $codes 'INTEGRITY_GATE' } } }
                if ([string]$card.publication.state -ceq 'accepted-manuscript' -and $card.integrity.publisherRecordChecked -ne $true) { Add-Code $codes 'INTEGRITY_GATE' }
                if ($null -ne $card.publication.preprint -and $card.integrity.preprintHistoryChecked -ne $true) { Add-Code $codes 'INTEGRITY_GATE' }
                foreach ($name in @('publisherRecordChecked','doiMetadataChecked','preprintHistoryChecked','mathReviewMetadataChecked')) { if (-not ($card.integrity.$name -is [bool])) { Add-Code $codes 'INTEGRITY_GATE' } }
            }
            [void](Test-StringArray $card.integrity.negativeQueryIds $false $codes)
            [void](Test-StringArray $card.integrity.correctionSourceIds $true $codes)
            [void](Test-StringArray $card.integrity.retractionSourceIds $true $codes)
            $cardRuns = @($Data.searchRuns | Where-Object { [string]$_.cardId -ceq [string]$card.id })
            $knownNegative = @($cardRuns | ForEach-Object { @($_.negativeQueries) } | ForEach-Object { [string]$_.id })
            foreach ($negativeId in @($card.integrity.negativeQueryIds)) { if ($knownNegative -cnotcontains [string]$negativeId) { Add-Code $codes 'NEGATIVE_REFERENCE_MISSING' } }
            $allNegativeQueries = @($cardRuns | ForEach-Object { @($_.negativeQueries) })
            $allHits = @($allNegativeQueries | ForEach-Object { @($_.hits) })
            $blockingHits = @($allHits | Where-Object { [string]$_.impact -ceq 'adverse' -or $_.resolved -ne $true })
            $inconclusiveQueries = @($allNegativeQueries | Where-Object { [string]$_.outcome -ceq 'inconclusive' })
            if (($blockingHits.Count -gt 0 -or $inconclusiveQueries.Count -gt 0) -and $isVerifiedAdopt) { Add-Code $codes 'NEGATIVE_HIT_UNRESOLVED' }
            $expectedIntegrityOutcome = if ($blockingHits.Count -gt 0 -or $inconclusiveQueries.Count -gt 0) { 'blocked' } elseif ($allHits.Count -gt 0) { 'resolved-non-adverse-hits' } else { 'clear-within-recorded-scope' }
            if ([string]$card.integrity.outcome -cne $expectedIntegrityOutcome) { Add-Code $codes 'INTEGRITY_OUTCOME_CONFLICT' }
        }

        [void](Test-StringArray $card.searchRunIds $false $codes)
        [void](Test-StringArray $card.sourceIds $false $codes)
        foreach ($runId in @($card.searchRunIds)) { if (-not $runById.ContainsKey([string]$runId)) { Add-Code $codes 'CARD_SEARCH_RUN_MISSING' } }
        $requiredSources = New-Object System.Collections.ArrayList
        if ($null -ne $card.claim -and (Has-Property $card.claim 'primarySourceId')) { [void]$requiredSources.Add([string]$card.claim.primarySourceId) }
        foreach ($route in @($card.confirmationRoutes)) { if (Has-Property $route 'sourceId') { [void]$requiredSources.Add([string]$route.sourceId) } }
        if ($null -ne $card.publication -and $null -ne $card.publication.preprint) { [void]$requiredSources.Add([string]$card.publication.preprint.sourceId) }
        if ($null -ne $card.publication -and $null -ne $card.publication.versionOfRecord) { [void]$requiredSources.Add([string]$card.publication.versionOfRecord.sourceId) }
        if ($null -ne $card.integrity) {
            foreach ($sourceId in @($card.integrity.correctionSourceIds) + @($card.integrity.retractionSourceIds)) { [void]$requiredSources.Add([string]$sourceId) }
        }
        foreach ($linkedRun in @($Data.searchRuns | Where-Object { [string]$_.cardId -ceq [string]$card.id })) {
            foreach ($negative in @($linkedRun.negativeQueries)) { foreach ($hit in @($negative.hits)) { if (Has-Property $hit 'sourceId') { [void]$requiredSources.Add([string]$hit.sourceId) } } }
        }
        foreach ($sourceId in @($requiredSources | Sort-Object -Unique)) { if (@($card.sourceIds) -cnotcontains [string]$sourceId) { Add-Code $codes 'CARD_SOURCE_REFERENCE_MISSING' } }

        if (Test-ShapeCode $card.prerequisites @('bookPaths','missingBacklogIds') @() $codes) {
            [void](Test-StringArray $card.prerequisites.bookPaths $false $codes)
            [void](Test-StringArray $card.prerequisites.missingBacklogIds $true $codes)
            foreach ($path in @($card.prerequisites.bookPaths)) { if ([string]$path -cnotmatch '^book/[^/\\]+\.md$') { Add-Code $codes 'BOOK_PATH_INVALID' } }
        }
        if ($null -eq $card.monitoring) {
            if ($isVerifiedAdopt) { Add-Code $codes 'MONITORING_REQUIRED' }
        }
        elseif (Test-ShapeCode $card.monitoring @('kind','contentCheckedOn','frontierCheckedOn','dueOn','nextTaskId','triggersJa') @() $codes) {
            if (@($Data.policy.monitoringKinds) -cnotcontains [string]$card.monitoring.kind) { Add-Code $codes 'MONITORING_KIND_INVALID' }
            $contentDate = Get-DateValue $card.monitoring.contentCheckedOn $codes
            $frontierDate = Get-DateValue $card.monitoring.frontierCheckedOn $codes
            $dueDate = Get-DateValue $card.monitoring.dueOn $codes
            foreach ($date in @($contentDate,$frontierDate)) { if ($null -ne $date -and $null -ne $asOf -and $date -gt $asOf) { Add-Code $codes 'DATE_IN_FUTURE' } }
            if ($null -ne $frontierDate -and $null -ne $dueDate) {
                if ($dueDate -le $frontierDate) { Add-Code $codes 'MONITORING_DUE_ORDER' }
                $limit = if ([string]$card.monitoring.kind -ceq 'fast') { [int]$Data.policy.fastMaxDays } else { [int]$Data.policy.fieldMaxDays }
                if ($dueDate -gt $frontierDate.AddDays($limit)) { Add-Code $codes 'MONITORING_DUE_LIMIT' }
            }
            if ([string]$card.monitoring.nextTaskId -cnotmatch '^RES-[0-9]{3}$') { Add-Code $codes 'NEXT_TASK_INVALID' }
            if ($isVerifiedAdopt -and [string]$card.monitoring.nextTaskId -cne [string]$card.backlogId) { Add-Code $codes 'OWNER_TASK_MISMATCH' }
            [void](Test-StringArray $card.monitoring.triggersJa $false $codes)
        }

        $linkedRuns = @($Data.searchRuns | Where-Object { [string]$_.cardId -ceq [string]$card.id })
        foreach ($linkedRun in @($linkedRuns)) {
            if (@($linkedRun.queryBasis.mscCodes) -cnotcontains [string]$card.classification.primaryMsc) { Add-Code $codes 'RUN_PRIMARY_MSC_MISSING' }
        }
        $adoptCandidates = @($linkedRuns | ForEach-Object { @($_.candidates) } | Where-Object { [string]$_.decision -ceq 'adopt' })
        if ($isVerifiedAdopt -and $adoptCandidates.Count -ne 1) { Add-Code $codes 'CANDIDATE_CARD_DECISION_MISMATCH' }
        if (-not $isVerifiedAdopt -and $adoptCandidates.Count -gt 0) { Add-Code $codes 'CANDIDATE_CARD_DECISION_MISMATCH' }
    }

    foreach ($run in @($Data.searchRuns)) {
        if (-not $cardById.ContainsKey([string]$run.cardId)) { Add-Code $codes 'SEARCH_RUN_ORPHAN' }
        elseif (@($cardById[[string]$run.cardId].searchRunIds) -cnotcontains [string]$run.id) { Add-Code $codes 'SEARCH_RUN_BACKLINK_MISSING' }
    }
    return @($codes)
}

function Copy-JsonObject($Object) {
    return (($Object | ConvertTo-Json -Depth 100 -Compress) | ConvertFrom-Json)
}

function Apply-Mutation($Clone, [string]$Mutation) {
    $card = $Clone.cards[0]
    $run = $Clone.searchRuns[0]
    $baseDate = [datetime]::ParseExact([string]$Clone.asOf, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $fastLimitDate = $baseDate.AddDays([int]$Clone.policy.fastMaxDays).ToString('yyyy-MM-dd')
    $fieldLimitDate = $baseDate.AddDays([int]$Clone.policy.fieldMaxDays).ToString('yyyy-MM-dd')
    switch ($Mutation) {
        'none' {}
        'duplicate-card-id' { $Clone.cards = @($Clone.cards + (Copy-JsonObject $card)) }
        'unknown-msc' { $card.classification.primaryMsc = '99X99' }
        'preprint-peer-reviewed' { $card.publication.state = 'preprint-only'; $card.publication.peerReviewStatus = 'peer-reviewed' }
        'remove-vor-doi' { $card.publication.versionOfRecord.PSObject.Properties.Remove('doi') }
        'unversioned-preprint' { $card.publication.preprint.identifier = 'arXiv:2404.02244' }
        'remove-primary-locator' { $card.claim.locator.theorem = '' }
        'remove-independent-route' { $card.confirmationRoutes = @($card.confirmationRoutes[0]) }
        'same-source-independent-route' { $card.confirmationRoutes[1].sourceId = $card.confirmationRoutes[0].sourceId }
        'metadata-independent-route' { $card.confirmationRoutes[1].kind = 'bibliographic-metadata' }
        'remove-negative-search' { $run.negativeQueries = @(); $card.integrity.negativeQueryIds = @() }
        'negative-hit-unresolved' { $run.negativeQueries[0].hits[0].resolved = $false }
        'negative-hit-adverse-resolved' { $run.negativeQueries[0].hits[0].impact = 'adverse'; $run.negativeQueries[0].hits[0].resolved = $true }
        'negative-hit-impact-invalid' { $run.negativeQueries[0].hits[0].impact = 'unknown' }
        'negative-hit-resolution-missing' { $run.negativeQueries[0].hits[0].resolutionJa = '' }
        'negative-hit-count-mismatch' { $run.negativeQueries[0].relevantHitCount = [int]$run.negativeQueries[0].relevantHitCount + 1 }
        'negative-no-hit-valid' { $run.negativeQueries[0].hits = @(); $run.negativeQueries[0].relevantHitCount = 0; $run.negativeQueries[0].outcome = 'no-relevant-hit' }
        'fast-at-limit' { $card.monitoring.kind = 'fast'; $card.monitoring.contentCheckedOn = $Clone.asOf; $card.monitoring.frontierCheckedOn = $Clone.asOf; $card.monitoring.dueOn = $fastLimitDate }
        'fast-over-limit' { $card.monitoring.kind = 'fast'; $card.monitoring.contentCheckedOn = $Clone.asOf; $card.monitoring.frontierCheckedOn = $Clone.asOf; $card.monitoring.dueOn = $baseDate.AddDays([int]$Clone.policy.fastMaxDays + 1).ToString('yyyy-MM-dd') }
        'field-at-limit' { $card.monitoring.kind = 'field'; $card.monitoring.contentCheckedOn = $Clone.asOf; $card.monitoring.frontierCheckedOn = $Clone.asOf; $card.monitoring.dueOn = $fieldLimitDate }
        'field-over-limit' { $card.monitoring.kind = 'field'; $card.monitoring.contentCheckedOn = $Clone.asOf; $card.monitoring.frontierCheckedOn = $Clone.asOf; $card.monitoring.dueOn = $baseDate.AddDays([int]$Clone.policy.fieldMaxDays + 1).ToString('yyyy-MM-dd') }
        'future-check-date' { $card.monitoring.contentCheckedOn = $baseDate.AddDays(1).ToString('yyyy-MM-dd') }
        'due-not-after-check' { $card.monitoring.dueOn = [string]$card.monitoring.frontierCheckedOn }
        'query-count-mismatch' { $run.queries[0].screening.screenedCount = 0 }
        'query-expression-missing' { $run.queries[0].executedExpression = '' }
        'query-screening-order-missing' { $run.queries[0].screening.order = '' }
        'query-date-before-window' { $windowStart = [datetime]::ParseExact([string]$run.window.from, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture); $run.queries[0].executedOn = $windowStart.AddDays(-1).ToString('yyyy-MM-dd') }
        'negative-retrieval-status-invalid' { $run.negativeQueries[0].retrievalStatus = 'unknown' }
        'policy-days-string' { $Clone.policy.fastMaxDays = '90' }
        'publication-year-string' { $card.publication.versionOfRecord.publicationYear = '2026' }
        'accepted-date-future' { $card.publication.versionOfRecord.acceptedOn = $baseDate.AddDays(1).ToString('yyyy-MM-dd') }
        'version-correspondence-future' { $card.publication.versionCorrespondence.checkedOn = $baseDate.AddDays(1).ToString('yyyy-MM-dd') }
        'version-correspondence-before-acceptance' { $accepted = [datetime]::ParseExact([string]$card.publication.versionOfRecord.acceptedOn, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture); $card.publication.versionCorrespondence.checkedOn = $accepted.AddDays(-1).ToString('yyyy-MM-dd') }
        'route-date-future' { $card.confirmationRoutes[0].checkedOn = $baseDate.AddDays(1).ToString('yyyy-MM-dd') }
        'route-before-acceptance' { $accepted = [datetime]::ParseExact([string]$card.publication.versionOfRecord.acceptedOn, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture); $card.confirmationRoutes[0].checkedOn = $accepted.AddDays(-1).ToString('yyyy-MM-dd') }
        'preprint-date-order' { $card.publication.preprint.firstPostedOn = ([datetime]::ParseExact([string]$card.publication.preprint.versionPostedOn, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)).AddDays(1).ToString('yyyy-MM-dd') }
        'preprint-date-future' { $card.publication.preprint.versionPostedOn = $baseDate.AddDays(1).ToString('yyyy-MM-dd') }
        'integrity-outcome-missing' { $card.integrity.outcome = $null }
        'integrity-note-missing' { $card.integrity.noteJa = '' }
        'unknown-correction-source' { $card.integrity.correctionSourceIds = @('SRC-FIXTURE-UNKNOWN') }
        'duplicate-route-id' { $card.confirmationRoutes[1].id = $card.confirmationRoutes[0].id }
        'invalid-extra-independent-route' { $extra = Copy-JsonObject $card.confirmationRoutes[1]; $extra.id = 'CR-FIXTURE-INVALID'; $extra.sourceId = [string]$card.claim.primarySourceId; $extra.independentOfPrimary = $false; $card.confirmationRoutes = @($card.confirmationRoutes + $extra) }
        'run-primary-msc-missing' { $run.queryBasis.mscCodes = @('12H05') }
        'verified-without-adopt-candidate' { $run.candidates[0].decision = 'defer' }
        'book-path-escape' { $card.prerequisites.bookPaths[0] = 'book/..\BACKLOG.md' }
        'owner-task-mismatch' { $card.monitoring.nextTaskId = 'RES-011' }
        'candidate-valid' { $card.workflowState = 'candidate'; $card.decision = 'defer'; $card.classification.coverageMscMajors = @(); $run.candidates[0].decision = 'defer' }
        'investigating-valid' { $card.workflowState = 'investigating'; $card.decision = 'defer'; $card.classification.coverageMscMajors = @(); $run.candidates[0].decision = 'defer' }
        'hold-valid' { $card.workflowState = 'hold'; $card.decision = 'defer'; $card.classification.coverageMscMajors = @(); $run.candidates[0].decision = 'defer' }
        'retracted-valid' { $card.workflowState = 'retracted'; $card.decision = 'reject'; $card.classification.coverageMscMajors = @(); $run.candidates[0].decision = 'reject' }
        'retired-valid' { $card.workflowState = 'retired'; $card.decision = 'reject'; $card.classification.coverageMscMajors = @(); $run.candidates[0].decision = 'reject' }
        'candidate-minimal-valid' { $card.workflowState = 'candidate'; $card.decision = 'defer'; $card.classification.coverageMscMajors = @(); $card.claim = $null; $card.publication = $null; $card.confirmationRoutes = @(); $card.integrity = $null; $card.monitoring = $null; $run.candidates[0].decision = 'defer' }
        'verified-preprint-valid' { $card.publication.state = 'preprint-only'; $card.publication.peerReviewStatus = 'not-peer-reviewed'; $card.publication.versionOfRecord = $null; $card.publication.versionCorrespondence = $null; $card.claim.primarySourceId = [string]$card.publication.preprint.sourceId; $card.confirmationRoutes[0].sourceId = [string]$card.publication.preprint.sourceId; $card.integrity.publisherRecordChecked = $false; $card.integrity.doiMetadataChecked = $false; $card.integrity.preprintHistoryChecked = $true; $card.integrity.mathReviewMetadataChecked = $false }
        'verified-accepted-valid' { $card.publication.state = 'accepted-manuscript'; $card.publication.peerReviewStatus = 'accepted'; $card.publication.versionOfRecord = $null; $card.publication.versionCorrespondence = $null; $card.claim.primarySourceId = [string]$card.publication.preprint.sourceId; $card.confirmationRoutes[0].sourceId = [string]$card.publication.preprint.sourceId; $card.integrity.publisherRecordChecked = $true; $card.integrity.doiMetadataChecked = $false; $card.integrity.preprintHistoryChecked = $true; $card.integrity.mathReviewMetadataChecked = $false }
        'deferred-card-verified' { $card.decision = 'defer' }
        'retracted-card-coverage' { $card.workflowState = 'retracted'; $card.decision = 'reject' }
        'orphan-search-run' { $run.cardId = 'RF-11-999' }
        'missing-search-run' { $card.searchRunIds = @('SR-MISSING') }
        'missing-source-reference' { $card.sourceIds = @($card.sourceIds | Where-Object { $_ -cne [string]$card.claim.primarySourceId }) }
        'profile-order-permutation' { $first = $Clone.searchProfiles[0]; $Clone.searchProfiles[0] = $Clone.searchProfiles[1]; $Clone.searchProfiles[1] = $first }
        default { throw ('Unknown fixture mutation: ' + $Mutation) }
    }
}

function Test-CoverageProjectionCore($Data, $Coverage) {
    $codes = New-Object System.Collections.ArrayList
    $expectedCodes = @($Data.searchProfiles | ForEach-Object { [string]$_.mscMajor })
    $asOf = Get-DateValue $Data.asOf $codes
    if ($null -eq $Coverage -or -not ($Coverage -is [System.Management.Automation.PSCustomObject])) { Add-Code $codes 'COVERAGE_SCHEMA'; return @($codes) }
    if (-not (Has-Property $Coverage 'schemaVersion') -or -not (Test-JsonInteger $Coverage.schemaVersion) -or [int]$Coverage.schemaVersion -ne 2) { Add-Code $codes 'COVERAGE_SCHEMA' }
    if (-not (Has-Property $Coverage 'mscCoverage') -or -not ($Coverage.mscCoverage -is [System.Array])) { Add-Code $codes 'COVERAGE_SCHEMA' }
    else {
        $expectedByMajor = @{}
        $cardById = @{}
        foreach ($card in @($Data.cards | Where-Object { [string]$_.workflowState -ceq 'verified' -and [string]$_.decision -ceq 'adopt' })) { $cardById[[string]$card.id] = $card }
        foreach ($record in @($Coverage.mscCoverage)) {
            if (-not (Has-Property $record 'code') -or -not (Test-Text $record.code)) { Add-Code $codes 'COVERAGE_SCHEMA'; continue }
            if ($expectedByMajor.ContainsKey([string]$record.code)) { Add-Code $codes 'COVERAGE_CODE_DUPLICATE' }
            else { $expectedByMajor[[string]$record.code] = New-Object System.Collections.ArrayList }
        }
        $actualCodes = @($expectedByMajor.Keys | Sort-Object)
        $expectedSorted = @($expectedCodes | Sort-Object)
        if (($actualCodes -join ',') -cne ($expectedSorted -join ',')) { Add-Code $codes 'COVERAGE_CODE_SET' }
        foreach ($card in @($cardById.Values)) {
            foreach ($major in @($card.classification.coverageMscMajors)) {
                if (-not $expectedByMajor.ContainsKey([string]$major)) { Add-Code $codes 'COVERAGE_MSC_MISSING' }
                else { [void]$expectedByMajor[[string]$major].Add([string]$card.id) }
            }
        }
        foreach ($record in @($Coverage.mscCoverage)) {
            if (-not (Has-Property $record 'code') -or -not $expectedByMajor.ContainsKey([string]$record.code)) { continue }
            if (-not (Has-Property $record 'lastChecked')) { Add-Code $codes 'COVERAGE_LAST_CHECKED'; continue }
            $coverageDate = Get-DateValue $record.lastChecked $codes
            if ($null -ne $coverageDate -and $null -ne $asOf -and $coverageDate -gt $asOf) { Add-Code $codes 'COVERAGE_LAST_CHECKED' }
            if (-not (Has-Property $record 'researchCardIds') -or -not ($record.researchCardIds -is [System.Array])) { Add-Code $codes 'COVERAGE_PROJECTION'; continue }
            $expected = @($expectedByMajor[[string]$record.code] | Sort-Object -Unique)
            $actual = @($record.researchCardIds | ForEach-Object { [string]$_ })
            if (($actual -join ',') -cne ($expected -join ',')) { Add-Code $codes 'COVERAGE_PROJECTION' }
            if ($actual.Count -gt 0) {
                foreach ($cardId in @($actual)) {
                    if (-not $cardById.ContainsKey([string]$cardId)) { Add-Code $codes 'COVERAGE_PROJECTION'; continue }
                    $frontierDate = Get-DateValue $cardById[[string]$cardId].monitoring.frontierCheckedOn $codes
                    if ($null -ne $coverageDate -and $null -ne $frontierDate -and $coverageDate -lt $frontierDate) { Add-Code $codes 'COVERAGE_LAST_CHECKED' }
                }
            }
        }
    }
    if (-not (Has-Property $Coverage 'educationCoverage') -or -not ($Coverage.educationCoverage -is [System.Array])) { Add-Code $codes 'EDUCATION_COVERAGE_SCHEMA' }
    else {
        foreach ($record in @($Coverage.educationCoverage)) {
            if (-not (Has-Property $record 'researchCardIds') -or -not ($record.researchCardIds -is [System.Array])) { Add-Code $codes 'EDUCATION_COVERAGE_PROJECTION' }
            elseif (@($record.researchCardIds).Count -ne 0) { Add-Code $codes 'EDUCATION_COVERAGE_PROJECTION' }
        }
    }
    return @($codes)
}

function New-CoverageFixture($Data) {
    $mscRecords = New-Object System.Collections.ArrayList
    foreach ($profile in @($Data.searchProfiles)) {
        $ids = @($Data.cards | Where-Object { [string]$_.workflowState -ceq 'verified' -and [string]$_.decision -ceq 'adopt' -and @($_.classification.coverageMscMajors) -ccontains [string]$profile.mscMajor } | ForEach-Object { [string]$_.id } | Sort-Object -Unique)
        [void]$mscRecords.Add([pscustomobject]@{ code = [string]$profile.mscMajor; lastChecked = [string]$Data.asOf; researchCardIds = [array]$ids })
    }
    return [pscustomobject]@{
        schemaVersion = 2
        mscCoverage = [array]$mscRecords
        educationCoverage = @([pscustomobject]@{ id = 'FIXTURE-EDUCATION'; researchCardIds = @() })
    }
}

function Apply-CoverageMutation($Coverage, $Data, [string]$Mutation) {
    switch ($Mutation) {
        'coverage-baseline' {}
        'education-card-projection' { $Coverage.educationCoverage[0].researchCardIds = @([string]$Data.cards[0].id) }
        'coverage-stale-last-checked' {
            $major = [string]$Data.cards[0].classification.coverageMscMajors[0]
            $record = @($Coverage.mscCoverage | Where-Object { [string]$_.code -ceq $major })[0]
            $frontier = [datetime]::ParseExact([string]$Data.cards[0].monitoring.frontierCheckedOn, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
            $record.lastChecked = $frontier.AddDays(-1).ToString('yyyy-MM-dd')
        }
        'coverage-code-missing' { $Coverage.mscCoverage = @($Coverage.mscCoverage | Select-Object -Skip 1) }
        'coverage-code-unknown' { $Coverage.mscCoverage += @([pscustomobject]@{ code='99'; lastChecked=[string]$Data.asOf; researchCardIds=@() }) }
        'coverage-date-future' { $asOf=[datetime]::ParseExact([string]$Data.asOf, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture); $Coverage.mscCoverage[0].lastChecked=$asOf.AddDays(1).ToString('yyyy-MM-dd') }
        default { throw ('Unknown coverage fixture mutation: ' + $Mutation) }
    }
}

function Test-RecheckProjectionCore($Data, $Selection) {
    $codes = New-Object System.Collections.ArrayList
    if ($null -eq $Selection -or -not ($Selection -is [System.Management.Automation.PSCustomObject]) -or -not (Has-Property $Selection 'researchRechecks') -or -not ($Selection.researchRechecks -is [System.Array])) { Add-Code $codes 'RECHECK_PROJECTION'; return @($codes) }
    $expectedRechecks = @($Data.cards | Where-Object { [string]$_.workflowState -ceq 'verified' -and [string]$_.decision -ceq 'adopt' } | ForEach-Object {
        '{0}|{1}|{2}|{3}|{4}' -f $_.id,$_.monitoring.kind,$_.monitoring.frontierCheckedOn,$_.monitoring.dueOn,$_.monitoring.nextTaskId
    } | Sort-Object)
    $actualRechecks = New-Object System.Collections.ArrayList
    foreach ($recheck in @($Selection.researchRechecks)) {
        if (-not (Test-ShapeCode $recheck @('cardId','kind','checkedOn','dueOn','backlogId') @() $codes)) { continue }
        [void]$actualRechecks.Add(('{0}|{1}|{2}|{3}|{4}' -f $recheck.cardId,$recheck.kind,$recheck.checkedOn,$recheck.dueOn,$recheck.backlogId))
    }
    $actualSorted = @($actualRechecks | Sort-Object)
    if (($actualSorted -join "`n") -cne ($expectedRechecks -join "`n")) { Add-Code $codes 'RECHECK_PROJECTION' }
    return @($codes)
}

function New-RecheckFixture($Data) {
    $records = @($Data.cards | Where-Object { [string]$_.workflowState -ceq 'verified' -and [string]$_.decision -ceq 'adopt' } | ForEach-Object {
        [pscustomobject]@{ cardId=[string]$_.id; kind=[string]$_.monitoring.kind; checkedOn=[string]$_.monitoring.frontierCheckedOn; dueOn=[string]$_.monitoring.dueOn; backlogId=[string]$_.monitoring.nextTaskId }
    })
    return [pscustomobject]@{ researchRechecks=[array]$records }
}

function Test-ExternalProjection($Data) {
    $sourceText = Read-StrictUtf8Text (Join-Path $root 'SOURCES.md') 'SOURCES.md'
    $backlogText = Read-StrictUtf8Text (Join-Path $root 'BACKLOG.md') 'BACKLOG.md'
    $coverageText = Read-StrictUtf8Text (Join-Path $root 'metadata\coverage.json') 'metadata/coverage.json'
    $selectionText = Read-StrictUtf8Text (Join-Path $root 'metadata\task-selection.json') 'metadata/task-selection.json'
    if ($null -eq $sourceText -or $null -eq $backlogText -or $null -eq $coverageText -or $null -eq $selectionText) { return }
    $coverage = ConvertFrom-StrictJson $coverageText 'metadata/coverage.json'
    $selection = ConvertFrom-StrictJson $selectionText 'metadata/task-selection.json'
    if ($null -eq $coverage -or $null -eq $selection) { return }

    $sourceIds = @([regex]::Matches($sourceText, '(?m)^#### (?<id>SRC-[A-Z0-9-]+)\s*$') | ForEach-Object { $_.Groups['id'].Value })
    $referencedSources = New-Object System.Collections.ArrayList
    foreach ($card in @($Data.cards)) { foreach ($id in @($card.sourceIds)) { [void]$referencedSources.Add([string]$id) } }
    foreach ($run in @($Data.searchRuns)) {
        foreach ($query in @($run.queries)) { [void]$referencedSources.Add([string]$query.providerSourceId) }
        foreach ($negative in @($run.negativeQueries)) {
            foreach ($id in @($negative.providerSourceIds)) { [void]$referencedSources.Add([string]$id) }
            foreach ($hit in @($negative.hits)) { [void]$referencedSources.Add([string]$hit.sourceId) }
        }
    }
    foreach ($card in @($Data.cards)) {
        if ($null -ne $card.integrity) { foreach ($id in @($card.integrity.correctionSourceIds) + @($card.integrity.retractionSourceIds)) { [void]$referencedSources.Add([string]$id) } }
    }
    foreach ($id in @($referencedSources | Sort-Object -Unique)) { if ($sourceIds -cnotcontains [string]$id) { Add-Error 'SOURCE_MISSING' ('Source ID is not registered: ' + $id) } }

    $backlogIds = @([regex]::Matches($backlogText, '(?m)^- \[[ x]\] \[P[0-3]\]\[R[0-9]{3}\]\[(?<id>[A-Z]+-[0-9]{3})\]') | ForEach-Object { $_.Groups['id'].Value })
    $openBacklogIds = @([regex]::Matches($backlogText, '(?m)^- \[ \] \[P[0-3]\]\[R[0-9]{3}\]\[(?<id>[A-Z]+-[0-9]{3})\]') | ForEach-Object { $_.Groups['id'].Value })
    $bookRoot = [IO.Path]::GetFullPath((Join-Path $root 'book'))
    $bookPrefix = $bookRoot.TrimEnd([IO.Path]::DirectorySeparatorChar,[IO.Path]::AltDirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
    foreach ($card in @($Data.cards)) {
        $backlogReferences = @([string]$card.backlogId) + @($card.prerequisites.missingBacklogIds)
        if ($null -ne $card.monitoring) { $backlogReferences += @([string]$card.monitoring.nextTaskId) }
        foreach ($id in @($backlogReferences)) {
            if ($backlogIds -cnotcontains [string]$id) { Add-Error 'BACKLOG_MISSING' ('Backlog ID is not registered: ' + $id) }
        }
        foreach ($path in @($card.prerequisites.bookPaths)) {
            try { $fullPath = [IO.Path]::GetFullPath((Join-Path $root ([string]$path).Replace('/', [IO.Path]::DirectorySeparatorChar))) }
            catch { Add-Error 'BOOK_PATH_INVALID' ('Book path cannot be normalized: ' + $path); continue }
            if (-not $fullPath.StartsWith($bookPrefix,[StringComparison]::OrdinalIgnoreCase)) { Add-Error 'BOOK_PATH_ESCAPE' ('Book path escapes workspace/book: ' + $path); continue }
            if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) { Add-Error 'BOOK_PATH_MISSING' ('Book path does not exist: ' + $path) }
        }
        if ([string]$card.workflowState -ceq 'verified' -and [string]$card.decision -ceq 'adopt') {
            if ([string]$card.backlogId -cne [string]$card.monitoring.nextTaskId) { Add-Error 'OWNER_TASK_MISMATCH' ('Verified card owner and next task differ: ' + $card.id) }
            elseif ($openBacklogIds -cnotcontains [string]$card.backlogId) { Add-Error 'BACKLOG_NOT_OPEN' ('Verified card owner must be an unfinished backlog item: ' + $card.backlogId) }
        }
    }

    foreach ($code in @(Test-CoverageProjectionCore $Data $coverage)) { Add-Error $code 'metadata/coverage.json projection is invalid.' }

    foreach ($code in @(Test-RecheckProjectionCore $Data $selection)) { Add-Error $code 'task-selection researchRechecks is not an exact projection of active cards.' }
}

function Get-GeneratedBlock($Data) {
    $lines = New-Object System.Collections.ArrayList
    $stateLabels = @{ 'candidate'='候補'; 'investigating'='調査中'; 'verified'='検証済み'; 'hold'='保留'; 'retracted'='撤回'; 'retired'='追跡終了' }
    $publicationLabels = @{ 'preprint-only'='プレプリントのみ'; 'accepted-manuscript'='受理原稿'; 'version-of-record'='正式版' }
    $peerReviewLabels = @{ 'not-peer-reviewed'='未査読'; 'accepted'='受理済み'; 'peer-reviewed'='査読済み'; 'unknown'='未確認' }
    $monitoringLabels = @{ 'fast'='短周期'; 'field'='分野周期' }
    $routeLabels = @{ 'scholarly-index'='文献索引'; 'preprint'='プレプリント'; 'publication-status'='刊行状態'; 'citation-followup'='後続文献' }
    $outcomeLabels = @{ 'no-relevant-hit'='関連する問題なし'; 'relevant-hit'='関連情報あり'; 'inconclusive'='判定保留' }
    $impactLabels = @{ 'adverse'='主張へ不利'; 'non-adverse'='主張を無効にしない' }
    $decisionLabels = @{ 'adopt'='採用'; 'defer'='保留'; 'reject'='不採用' }
    [void]$lines.Add('<!-- BEGIN GENERATED RESEARCH CARDS -->')
    [void]$lines.Add(('基準日: {0}' -f $Data.asOf))
    [void]$lines.Add('')
    [void]$lines.Add('## 集計')
    [void]$lines.Add('')
    $verified = @($Data.cards | Where-Object { [string]$_.workflowState -ceq 'verified' }).Count
    $fast = @($Data.cards | Where-Object { $null -ne $_.monitoring -and [string]$_.monitoring.kind -ceq 'fast' }).Count
    $field = @($Data.cards | Where-Object { $null -ne $_.monitoring -and [string]$_.monitoring.kind -ceq 'field' }).Count
    [void]$lines.Add('| 項目 | 件数 |')
    [void]$lines.Add('|---|---:|')
    [void]$lines.Add(('| MSC検索プロファイル | {0} |' -f $Data.searchProfiles.Count))
    [void]$lines.Add(('| 検索実行 | {0} |' -f $Data.searchRuns.Count))
    [void]$lines.Add(('| 研究カード | {0} |' -f $Data.cards.Count))
    [void]$lines.Add(('| 検証済み | {0} |' -f $verified))
    [void]$lines.Add(('| 短周期 / 分野周期 | {0} / {1} |' -f $fast,$field))
    [void]$lines.Add('')
    [void]$lines.Add('## 研究カード')
    [void]$lines.Add('')
    [void]$lines.Add('| ID | MSC | 状態 | 公開状態 | 定理の仮定 | 主張 | 独立した位置づけ | 次回確認 | 次の担当 |')
    [void]$lines.Add('|---|---|---|---|---|---|---|---|---|')
    foreach ($card in @($Data.cards | Sort-Object { [string]$_.id })) {
        $independentIds = @($card.confirmationRoutes | Where-Object { [string]$_.kind -ceq 'independent-positioning' } | ForEach-Object { [string]$_.sourceId })
        $independent = if ($independentIds.Count -eq 0) { '未確認' } else { $independentIds -join '<br>' }
        $assumptions = if ($null -eq $card.claim) { '未確定' } else { @($card.claim.assumptionsJa | ForEach-Object { ([string]$_).Replace('|','\|').Replace("`r",' ').Replace("`n",' ') }) -join '<br>' }
        $claim = if ($null -eq $card.claim) { '未確定' } else { ([string]$card.claim.conclusionJa).Replace('|','\|').Replace("`r",' ').Replace("`n",' ') }
        $publicationSummary = if ($null -eq $card.publication) { '未確認' } else { '{0} / {1}' -f $publicationLabels[[string]$card.publication.state],$peerReviewLabels[[string]$card.publication.peerReviewStatus] }
        $nextCheck = if ($null -eq $card.monitoring) { '未設定' } else { '{0}（{1}）' -f $card.monitoring.dueOn,$monitoringLabels[[string]$card.monitoring.kind] }
        $nextTask = if ($null -eq $card.monitoring) { [string]$card.backlogId } else { [string]$card.monitoring.nextTaskId }
        [void]$lines.Add(('| {0} | {1} | {2} | {3} | {4} | {5} | {6} | {7} | {8} |' -f $card.id,$card.classification.primaryMsc,$stateLabels[[string]$card.workflowState],$publicationSummary,$assumptions,$claim,$independent,$nextCheck,$nextTask))
    }
    [void]$lines.Add('')
    [void]$lines.Add('## 分類上の注意')
    [void]$lines.Add('')
    [void]$lines.Add('| カード | 採用したMSC | メタデータ上の注意 |')
    [void]$lines.Add('|---|---|---|')
    foreach ($card in @($Data.cards | Sort-Object { [string]$_.id })) {
        $adoptedMsc = @([string]$card.classification.primaryMsc) + @($card.classification.secondaryMsc | ForEach-Object { [string]$_ })
        $classificationCaveat = ([string]$card.classification.metadataCaveatJa).Replace('|','\|').Replace("`r",' ').Replace("`n",' ')
        [void]$lines.Add(('| {0} | {1} | {2} |' -f $card.id,($adoptedMsc -join ', '),$classificationCaveat))
    }
    [void]$lines.Add('')
    [void]$lines.Add('MSC小分類は現在、書式と大分類の存在だけを機械検証する。MSC2020の小分類完全一覧との照合は今後の拡張事項である。')
    [void]$lines.Add('')
    [void]$lines.Add('## 検索実行')
    [void]$lines.Add('')
    foreach ($run in @($Data.searchRuns | Sort-Object { [string]$_.id })) {
        [void]$lines.Add(('### {0}' -f $run.id))
        [void]$lines.Add('')
        [void]$lines.Add(('- カード: `{0}`' -f $run.cardId))
        [void]$lines.Add(('- 調査期間: {0} から {1}' -f $run.window.from,$run.window.through))
        [void]$lines.Add(('- MSC: {0}' -f (@($run.queryBasis.mscCodes) -join ', ')))
        [void]$lines.Add('')
        [void]$lines.Add('| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |')
        [void]$lines.Add('|---|---|---|---|---:|---:|')
        foreach ($query in @($run.queries)) {
            $result = if ($null -eq $query.resultCount) { '未記録' } else { [string]$query.resultCount }
            $expression = ([string]$query.executedExpression).Replace('|','\|')
            [void]$lines.Add(('| {0} | {1} | {2} | `{3}` | {4} | {5} |' -f $query.id,$routeLabels[[string]$query.route],$query.providerSourceId,$expression,$result,$query.screening.screenedCount))
        }
        [void]$lines.Add('')
        [void]$lines.Add('| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |')
        [void]$lines.Add('|---|---|---:|---|---|')
        foreach ($negative in @($run.negativeQueries)) {
            $caveat = ([string]$negative.caveatJa).Replace('|','\|')
            $hitSummary = if (@($negative.hits).Count -eq 0) { 'なし' } else { @($negative.hits | ForEach-Object { $resolvedLabel = if ($_.resolved -eq $true) { '解決済み' } else { '未解決' }; ('`{0}`: {1} / {2} — {3}' -f $_.id,$impactLabels[[string]$_.impact],$resolvedLabel,([string]$_.resolutionJa).Replace('|','\|').Replace("`r",' ').Replace("`n",' ')) }) -join '<br>' }
            [void]$lines.Add(('| {0} | {1} | {2} | {3} | {4} |' -f $negative.id,$outcomeLabels[[string]$negative.outcome],$negative.relevantHitCount,$hitSummary,$caveat))
        }
        [void]$lines.Add('')
        [void]$lines.Add('| 候補 | 採否 | 理由コード | 記録 |')
        [void]$lines.Add('|---|---|---|---|')
        foreach ($candidate in @($run.candidates)) {
            $candidateNote = ([string]$candidate.noteJa).Replace('|','\|').Replace("`r",' ').Replace("`n",' ')
            [void]$lines.Add(('| `{0}` | {1} | {2} | {3} |' -f $candidate.identifier,$decisionLabels[[string]$candidate.decision],(@($candidate.reasonCodes) -join ', '),$candidateNote))
        }
        [void]$lines.Add('')
    }
    [void]$lines.Add('## MSC検索プロファイル')
    [void]$lines.Add('')
    [void]$lines.Add('| MSC大分類 | 論理式のひな型 | 経路 |')
    [void]$lines.Add('|---|---|---|')
    foreach ($profile in @($Data.searchProfiles)) {
        $profileRoutes = @($profile.routes | ForEach-Object { $routeLabels[[string]$_] }) -join '、'
        [void]$lines.Add(('| {0} | `{1}` | {2} |' -f $profile.mscMajor,$profile.logicalTemplate,$profileRoutes))
    }
    [void]$lines.Add('<!-- END GENERATED RESEARCH CARDS -->')
    return (@($lines) -join "`n")
}

if ($PrintGeneratedBlock -and $WriteLedger) { Add-Error 'ARGUMENT_CONFLICT' 'PrintGeneratedBlock and WriteLedger cannot be combined.'; Stop-IfErrors }
if ($HistoricalAsOf -and $WriteLedger) { Add-Error 'ARGUMENT_CONFLICT' 'HistoricalAsOf and WriteLedger cannot be combined.'; Stop-IfErrors }
if ($SkipExternalProjection -and $WriteLedger) { Add-Error 'ARGUMENT_CONFLICT' 'SkipExternalProjection and WriteLedger cannot be combined; ledger writes require all projection gates.'; Stop-IfErrors }
if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) { Add-Error 'MANIFEST_MISSING' 'metadata/research-cards.json is missing.'; Stop-IfErrors }
$manifestText = Read-StrictUtf8Text $manifestPath 'metadata/research-cards.json'
Stop-IfErrors
$manifest = ConvertFrom-StrictJson $manifestText 'metadata/research-cards.json'
Stop-IfErrors

$coreCodes = @(Test-Core $manifest)
foreach ($code in $coreCodes) { Add-Error $code 'Manifest invariant failed.' }

$requiredFixtureIds = @(
    'baseline-valid','duplicate-card-id','unknown-msc','policy-days-must-be-integer',
    'preprint-peer-reviewed','version-of-record-without-doi','publication-year-must-be-integer','accepted-date-in-future','unversioned-preprint','preprint-date-order','preprint-date-in-future','version-correspondence-in-future','version-correspondence-after-acceptance',
    'verified-without-primary-locator','missing-independent-route','same-source-independent-route','metadata-as-independent-route','duplicate-confirmation-route-id','invalid-extra-independent-route','confirmation-route-date-in-future','confirmation-route-after-acceptance',
    'missing-negative-search','negative-hit-unresolved','negative-hit-adverse-even-if-resolved','negative-hit-impact-invalid','negative-hit-resolution-required','negative-hit-count-mismatch','negative-no-hit-valid','negative-retrieval-status-enum',
    'fast-due-at-90-days','fast-due-over-90-days','field-due-at-365-days','field-due-over-365-days','future-check-date','due-not-after-check',
    'query-count-mismatch','query-expression-missing','query-screening-order-required','query-date-inside-window',
    'deferred-card-verified','verified-card-needs-adopt-candidate','candidate-state-valid','investigating-state-valid','hold-state-valid','retracted-card-coverage','retracted-state-valid','retired-state-valid','candidate-minimal-valid',
    'verified-preprint-only-valid','verified-accepted-manuscript-valid','integrity-outcome-required','integrity-note-required','unknown-correction-source','run-must-contain-primary-msc','book-path-cannot-escape','owner-next-task-must-match',
    'orphan-search-run','missing-search-run','missing-source-reference','profile-order-permutation','coverage-baseline-valid','education-coverage-must-be-empty','coverage-last-checked-not-stale','coverage-all-msc-codes-required','coverage-unknown-msc-code-rejected','coverage-date-not-in-future'
)
if (-not ($manifest.fixtures -is [System.Array]) -or $manifest.fixtures.Count -ne $requiredFixtureIds.Count) { Add-Error 'FIXTURE_SET' 'Fixture count is not the required fixed set.' }
else {
    $actualFixtureIds = @($manifest.fixtures | ForEach-Object { [string]$_.id })
    if (($actualFixtureIds -join ',') -cne ($requiredFixtureIds -join ',')) { Add-Error 'FIXTURE_SET' 'Fixture IDs or order do not match the required set.' }
    foreach ($fixture in @($manifest.fixtures)) {
        $fixtureCodes = New-Object System.Collections.ArrayList
        if (-not (Test-ShapeCode $fixture @('id','mutation','expectedErrorCode') @() $fixtureCodes)) { Add-Error 'FIXTURE_SHAPE' ('Invalid fixture shape: ' + [string]$fixture.id); continue }
        $clone = Copy-JsonObject $manifest
        if ([string]$fixture.mutation -in @('coverage-baseline','education-card-projection','coverage-stale-last-checked','coverage-code-missing','coverage-code-unknown','coverage-date-future')) {
            $fixtureCoverage = New-CoverageFixture $clone
            Apply-CoverageMutation $fixtureCoverage $clone ([string]$fixture.mutation)
            $actualCodes = @(Test-CoverageProjectionCore $clone $fixtureCoverage)
        }
        else {
            Apply-Mutation $clone ([string]$fixture.mutation)
            $actualCodes = @(Test-Core $clone)
            if ([string]$fixture.mutation -in @('candidate-valid','investigating-valid','hold-valid','retracted-valid','retired-valid','candidate-minimal-valid')) {
                $actualCodes += @(Test-CoverageProjectionCore $clone (New-CoverageFixture $clone))
                $actualCodes += @(Test-RecheckProjectionCore $clone (New-RecheckFixture $clone))
                try { [void](Get-GeneratedBlock $clone) } catch { $actualCodes += 'LEDGER_LIFECYCLE_RENDER' }
            }
        }
        if ($null -eq $fixture.expectedErrorCode) {
            if ($actualCodes.Count -ne 0) { Add-Error 'FIXTURE_UNEXPECTED_ERROR' ('Fixture {0} produced: {1}' -f $fixture.id,($actualCodes -join ',')) }
        }
        elseif ($actualCodes -cnotcontains [string]$fixture.expectedErrorCode) {
            Add-Error 'FIXTURE_EXPECTED_ERROR_MISSING' ('Fixture {0} did not produce {1}; actual={2}' -f $fixture.id,$fixture.expectedErrorCode,($actualCodes -join ','))
        }
    }
}

try {
    $zone = try { [TimeZoneInfo]::FindSystemTimeZoneById('Tokyo Standard Time') } catch { [TimeZoneInfo]::FindSystemTimeZoneById('Asia/Tokyo') }
    $today = [TimeZoneInfo]::ConvertTimeFromUtc([datetime]::UtcNow, $zone).Date
    $manifestAsOf = [datetime]::ParseExact([string]$manifest.asOf, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    if ($manifestAsOf -gt $today) { Add-Error 'ASOF_IN_FUTURE' ('asOf cannot be in the future in Japan: today=' + $today.ToString('yyyy-MM-dd')) }
    elseif (-not $HistoricalAsOf -and $manifestAsOf -ne $today) { Add-Error 'ASOF_NOT_TODAY' ('asOf must equal the current date in Japan: expected=' + $today.ToString('yyyy-MM-dd')) }
} catch { Add-Error 'TIMEZONE' 'Cannot resolve Japan time zone or parse asOf.' }

if (-not $SkipExternalProjection) { Test-ExternalProjection $manifest }

# Never mutate the human ledger when any manifest, fixture, clock, or projection gate failed.
Stop-IfErrors

if (-not (Test-Path -LiteralPath $ledgerPath -PathType Leaf)) { Add-Error 'LEDGER_MISSING' 'RESEARCH_CARDS.md is missing.' }
else {
    $ledgerText = Read-StrictUtf8Text $ledgerPath 'RESEARCH_CARDS.md'
    if ($null -ne $ledgerText) {
        $normalized = $ledgerText.Replace("`r`n","`n").Replace("`r","`n")
        $blockPattern = '(?s)<!-- BEGIN GENERATED RESEARCH CARDS -->.*?<!-- END GENERATED RESEARCH CARDS -->'
        $matches = [regex]::Matches($normalized, $blockPattern)
        if ($matches.Count -ne 1) { Add-Error 'LEDGER_MARKERS' 'Ledger must contain exactly one generated block.' }
        else {
            $expectedBlock = Get-GeneratedBlock $manifest
            if ($matches[0].Value -cne $expectedBlock) {
                if ($WriteLedger) {
                    $updated = $normalized.Substring(0,$matches[0].Index) + $expectedBlock + $normalized.Substring($matches[0].Index + $matches[0].Length)
                    if (-not $updated.EndsWith("`n")) { $updated += "`n" }
                    [IO.File]::WriteAllText($ledgerPath,$updated,$utf8NoBom)
                }
                else { Add-Error 'LEDGER_OUT_OF_SYNC' 'RESEARCH_CARDS.md generated block is out of sync.' }
            }
        }
    }
}

if ($PrintGeneratedBlock) { Write-Output (Get-GeneratedBlock $manifest) }
Stop-IfErrors
Write-Host ('Research-card validation succeeded: profiles={0}, runs={1}, cards={2}, fixtures={3}' -f $manifest.searchProfiles.Count,$manifest.searchRuns.Count,$manifest.cards.Count,$manifest.fixtures.Count)
exit 0
