[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Assert-Equal {
    param(
        [object]$Actual,
        [object]$Expected,
        [string]$Label
    )

    if ($Actual -ne $Expected) {
        throw (
            '{0}: expected {1}, actual {2}' -f
            $Label,
            $Expected,
            $Actual
        )
    }
}

function Assert-True {
    param(
        [bool]$Condition,
        [string]$Label
    )

    if (-not $Condition) {
        throw ('Assertion failed: {0}' -f $Label)
    }
}

function New-PropositionVariable {
    param([string]$Name)

    if ([string]::IsNullOrWhiteSpace($Name)) {
        throw 'A proposition variable must have a nonempty name.'
    }

    return [pscustomobject]@{
        Kind = 'Variable'
        Name = $Name
        Left = $null
        Right = $null
    }
}

function New-BinaryFormula {
    param(
        [ValidateSet('And', 'Implies')]
        [string]$Kind,
        [object]$Left,
        [object]$Right
    )

    return [pscustomobject]@{
        Kind = $Kind
        Name = $null
        Left = $Left
        Right = $Right
    }
}

function Get-FormulaKey {
    param([object]$Formula)

    switch ($Formula.Kind) {
        'Variable' {
            return [string]$Formula.Name
        }
        'And' {
            return (
                '({0} and {1})' -f
                (Get-FormulaKey -Formula $Formula.Left),
                (Get-FormulaKey -Formula $Formula.Right)
            )
        }
        'Implies' {
            return (
                '({0} -> {1})' -f
                (Get-FormulaKey -Formula $Formula.Left),
                (Get-FormulaKey -Formula $Formula.Right)
            )
        }
        default {
            throw ('Unknown formula kind: {0}' -f $Formula.Kind)
        }
    }
}

function Get-PropositionValue {
    param(
        [object]$Formula,
        [hashtable]$Valuation
    )

    switch ($Formula.Kind) {
        'Variable' {
            if (-not $Valuation.ContainsKey([string]$Formula.Name)) {
                throw ('The valuation omits variable {0}.' -f $Formula.Name)
            }
            return [bool]$Valuation[[string]$Formula.Name]
        }
        'And' {
            $leftValue = Get-PropositionValue `
                -Formula $Formula.Left `
                -Valuation $Valuation
            $rightValue = Get-PropositionValue `
                -Formula $Formula.Right `
                -Valuation $Valuation
            return $leftValue -and $rightValue
        }
        'Implies' {
            $leftValue = Get-PropositionValue `
                -Formula $Formula.Left `
                -Valuation $Valuation
            $rightValue = Get-PropositionValue `
                -Formula $Formula.Right `
                -Valuation $Valuation
            return (-not $leftValue) -or $rightValue
        }
        default {
            throw ('Unknown formula kind: {0}' -f $Formula.Kind)
        }
    }
}

function Test-ModusPonensStep {
    param(
        [object]$Implication,
        [object]$Antecedent,
        [object]$Conclusion
    )

    if ($Implication.Kind -ne 'Implies') {
        return $false
    }

    $antecedentMatches =
        (Get-FormulaKey -Formula $Implication.Left) -eq
        (Get-FormulaKey -Formula $Antecedent)
    $conclusionMatches =
        (Get-FormulaKey -Formula $Implication.Right) -eq
        (Get-FormulaKey -Formula $Conclusion)
    return $antecedentMatches -and $conclusionMatches
}

function Test-Derivation {
    param([object[]]$Lines)

    for ($index = 0; $index -lt $Lines.Count; $index++) {
        $lineNumber = $index + 1
        $line = $Lines[$index]
        $references = [int[]]$line.References

        foreach ($reference in $references) {
            if ($reference -lt 1 -or $reference -ge $lineNumber) {
                return [pscustomobject]@{
                    IsValid = $false
                    CheckedLines = $index
                    FailedLine = $lineNumber
                    Reason = 'A rule reference must point to an earlier line.'
                }
            }
        }

        $isValidStep = $false
        switch ($line.Rule) {
            'Premise' {
                $isValidStep = $references.Count -eq 0
            }
            'AndEliminationLeft' {
                if ($references.Count -eq 1) {
                    $source = $Lines[$references[0] - 1].Formula
                    $isValidStep =
                        $source.Kind -eq 'And' -and
                        (Get-FormulaKey -Formula $source.Left) -eq
                        (Get-FormulaKey -Formula $line.Formula)
                }
            }
            'AndEliminationRight' {
                if ($references.Count -eq 1) {
                    $source = $Lines[$references[0] - 1].Formula
                    $isValidStep =
                        $source.Kind -eq 'And' -and
                        (Get-FormulaKey -Formula $source.Right) -eq
                        (Get-FormulaKey -Formula $line.Formula)
                }
            }
            'ModusPonens' {
                if ($references.Count -eq 2) {
                    $first = $Lines[$references[0] - 1].Formula
                    $second = $Lines[$references[1] - 1].Formula
                    $isValidStep =
                        (Test-ModusPonensStep `
                            -Implication $first `
                            -Antecedent $second `
                            -Conclusion $line.Formula) -or
                        (Test-ModusPonensStep `
                            -Implication $second `
                            -Antecedent $first `
                            -Conclusion $line.Formula)
                }
            }
            default {
                $isValidStep = $false
            }
        }

        if (-not $isValidStep) {
            return [pscustomobject]@{
                IsValid = $false
                CheckedLines = $index
                FailedLine = $lineNumber
                Reason = ('Rule check failed for {0}.' -f $line.Rule)
            }
        }
    }

    return [pscustomobject]@{
        IsValid = $true
        CheckedLines = $Lines.Count
        FailedLine = 0
        Reason = ''
    }
}

function New-PosetMorphism {
    param(
        [int]$Source,
        [int]$Target
    )

    if ($Source -lt 0 -or $Source -gt 2 -or $Target -lt 0 -or $Target -gt 2) {
        throw 'The source and target must belong to {0,1,2}.'
    }
    if ($Source -gt $Target) {
        throw 'A morphism exists only when source <= target.'
    }

    return [pscustomobject]@{
        Source = $Source
        Target = $Target
    }
}

function Get-MorphismKey {
    param([object]$Morphism)

    return ('{0}->{1}' -f $Morphism.Source, $Morphism.Target)
}

function Compose-PosetMorphisms {
    param(
        [object]$First,
        [object]$Second
    )

    if ($First.Target -ne $Second.Source) {
        throw (
            'The morphisms {0} and {1} are not composable in that order.' -f
            (Get-MorphismKey -Morphism $First),
            (Get-MorphismKey -Morphism $Second)
        )
    }

    return New-PosetMorphism `
        -Source $First.Source `
        -Target $Second.Target
}

function Get-ThreeElementPosetMorphisms {
    $morphisms = [System.Collections.Generic.List[object]]::new()
    for ($source = 0; $source -le 2; $source++) {
        for ($target = $source; $target -le 2; $target++) {
            [void]$morphisms.Add(
                (New-PosetMorphism -Source $source -Target $target)
            )
        }
    }
    return $morphisms.ToArray()
}

function Invoke-EvenOnesDfa {
    param(
        [string]$Word,
        [hashtable]$Transitions
    )

    $state = 'even'
    $trace = [System.Collections.Generic.List[string]]::new()
    [void]$trace.Add($state)

    foreach ($symbol in $Word.ToCharArray()) {
        if ($symbol -ne '0' -and $symbol -ne '1') {
            throw ('The DFA alphabet is {0,1}; found {0}.' -f $symbol)
        }

        $transitionKey = '{0}|{1}' -f $state, $symbol
        if (-not $Transitions.ContainsKey($transitionKey)) {
            throw ('The transition function omits {0}.' -f $transitionKey)
        }
        $state = [string]$Transitions[$transitionKey]
        [void]$trace.Add($state)
    }

    return [pscustomobject]@{
        Word = $Word
        FinalState = $state
        Accepted = $state -eq 'even'
        Trace = $trace.ToArray()
    }
}

$p = New-PropositionVariable -Name 'P'
$q = New-PropositionVariable -Name 'Q'
$pImpliesQ = New-BinaryFormula -Kind Implies -Left $p -Right $q
$modusPonensPremise = New-BinaryFormula `
    -Kind And `
    -Left $pImpliesQ `
    -Right $p
$modusPonensTautology = New-BinaryFormula `
    -Kind Implies `
    -Left $modusPonensPremise `
    -Right $q

$truthRows = @(
    foreach ($pValue in @($false, $true)) {
        foreach ($qValue in @($false, $true)) {
            $valuation = @{
                P = $pValue
                Q = $qValue
            }
            [pscustomobject]@{
                P = $pValue
                Q = $qValue
                Value = Get-PropositionValue `
                    -Formula $modusPonensTautology `
                    -Valuation $valuation
            }
        }
    }
)
$falseTruthRows = @($truthRows | Where-Object { -not $_.Value })
Assert-Equal -Actual $truthRows.Count -Expected 4 -Label 'truth-table row count'
Assert-Equal -Actual $falseTruthRows.Count -Expected 0 -Label 'tautology false-row count'

$validDerivation = [object[]]@(
    [pscustomobject]@{
        Formula = $modusPonensPremise
        Rule = 'Premise'
        References = [int[]]@()
    }
    [pscustomobject]@{
        Formula = $pImpliesQ
        Rule = 'AndEliminationLeft'
        References = [int[]](1)
    }
    [pscustomobject]@{
        Formula = $p
        Rule = 'AndEliminationRight'
        References = [int[]](1)
    }
    [pscustomobject]@{
        Formula = $q
        Rule = 'ModusPonens'
        References = [int[]](2, 3)
    }
)
$invalidDerivation = [object[]]@(
    $validDerivation[0],
    $validDerivation[1],
    $validDerivation[2],
    [pscustomobject]@{
        Formula = $p
        Rule = 'ModusPonens'
        References = [int[]](2, 3)
    }
)

$validDerivationResult = Test-Derivation -Lines $validDerivation
$invalidDerivationResult = Test-Derivation -Lines $invalidDerivation
Assert-True -Condition $validDerivationResult.IsValid -Label 'valid derivation'
Assert-Equal `
    -Actual $validDerivationResult.CheckedLines `
    -Expected 4 `
    -Label 'checked derivation lines'
Assert-True `
    -Condition (-not $invalidDerivationResult.IsValid) `
    -Label 'invalid derivation rejection'
Assert-Equal `
    -Actual $invalidDerivationResult.FailedLine `
    -Expected 4 `
    -Label 'invalid derivation failed line'
Assert-Equal `
    -Actual (Get-FormulaKey -Formula $validDerivation[-1].Formula) `
    -Expected 'Q' `
    -Label 'derivation conclusion'

$posetMorphisms = [object[]](Get-ThreeElementPosetMorphisms)
Assert-Equal -Actual $posetMorphisms.Count -Expected 6 -Label 'poset morphism count'

$identityChecks = 0
foreach ($morphism in $posetMorphisms) {
    $sourceIdentity = New-PosetMorphism `
        -Source $morphism.Source `
        -Target $morphism.Source
    $targetIdentity = New-PosetMorphism `
        -Source $morphism.Target `
        -Target $morphism.Target
    $afterSourceIdentity = Compose-PosetMorphisms `
        -First $sourceIdentity `
        -Second $morphism
    $beforeTargetIdentity = Compose-PosetMorphisms `
        -First $morphism `
        -Second $targetIdentity

    Assert-Equal `
        -Actual (Get-MorphismKey -Morphism $afterSourceIdentity) `
        -Expected (Get-MorphismKey -Morphism $morphism) `
        -Label ('left identity for ' + (Get-MorphismKey -Morphism $morphism))
    Assert-Equal `
        -Actual (Get-MorphismKey -Morphism $beforeTargetIdentity) `
        -Expected (Get-MorphismKey -Morphism $morphism) `
        -Label ('right identity for ' + (Get-MorphismKey -Morphism $morphism))
    $identityChecks += 2
}
Assert-Equal -Actual $identityChecks -Expected 12 -Label 'identity-law checks'

$associativityChecks = 0
foreach ($first in $posetMorphisms) {
    foreach ($second in $posetMorphisms) {
        if ($first.Target -ne $second.Source) {
            continue
        }
        foreach ($third in $posetMorphisms) {
            if ($second.Target -ne $third.Source) {
                continue
            }

            $firstThenSecond = Compose-PosetMorphisms `
                -First $first `
                -Second $second
            $leftAssociated = Compose-PosetMorphisms `
                -First $firstThenSecond `
                -Second $third
            $secondThenThird = Compose-PosetMorphisms `
                -First $second `
                -Second $third
            $rightAssociated = Compose-PosetMorphisms `
                -First $first `
                -Second $secondThenThird
            Assert-Equal `
                -Actual (Get-MorphismKey -Morphism $leftAssociated) `
                -Expected (Get-MorphismKey -Morphism $rightAssociated) `
                -Label (
                    'associativity for {0},{1},{2}' -f
                    (Get-MorphismKey -Morphism $first),
                    (Get-MorphismKey -Morphism $second),
                    (Get-MorphismKey -Morphism $third)
                )
            $associativityChecks++
        }
    }
}
Assert-Equal `
    -Actual $associativityChecks `
    -Expected 15 `
    -Label 'associativity checks'

$dfaTransitions = @{
    'even|0' = 'even'
    'even|1' = 'odd'
    'odd|0' = 'odd'
    'odd|1' = 'even'
}
$dfaTests = [object[]]@(
    [pscustomobject]@{ Word = ''; Expected = $true }
    [pscustomobject]@{ Word = '0'; Expected = $true }
    [pscustomobject]@{ Word = '1'; Expected = $false }
    [pscustomobject]@{ Word = '11'; Expected = $true }
    [pscustomobject]@{ Word = '1011'; Expected = $false }
    [pscustomobject]@{ Word = '1010'; Expected = $true }
)
$dfaResults = @(
    foreach ($test in $dfaTests) {
        $result = Invoke-EvenOnesDfa `
            -Word $test.Word `
            -Transitions $dfaTransitions
        Assert-Equal `
            -Actual $result.Accepted `
            -Expected $test.Expected `
            -Label ('DFA result for "{0}"' -f $test.Word)
        $result
    }
)
$acceptedCount = @($dfaResults | Where-Object { $_.Accepted }).Count
$rejectedCount = $dfaResults.Count - $acceptedCount
Assert-Equal -Actual $acceptedCount -Expected 4 -Label 'DFA accepted count'
Assert-Equal -Actual $rejectedCount -Expected 2 -Label 'DFA rejected count'

$dfaResultLabels = @(
    foreach ($result in $dfaResults) {
        $wordLabel = if ($result.Word.Length -eq 0) {
            'epsilon'
        }
        else {
            $result.Word
        }
        $decision = if ($result.Accepted) {
            'accept'
        }
        else {
            'reject'
        }
        '{0}:{1}' -f $wordLabel, $decision
    }
)

Write-Output (
    'CHECK truth_table: PASS formula={0} rows={1} false_rows={2}' -f
    (Get-FormulaKey -Formula $modusPonensTautology),
    $truthRows.Count,
    $falseTruthRows.Count
)
Write-Output (
    'CHECK derivation_rules: PASS sequent={0} |- Q lines={1} invalid_line_4_rejected={2}' -f
    (Get-FormulaKey -Formula $modusPonensPremise),
    $validDerivationResult.CheckedLines,
    (-not $invalidDerivationResult.IsValid)
)
Write-Output (
    'CHECK poset_category: PASS objects=3 morphisms={0} identity_checks={1} associativity_checks={2}' -f
    $posetMorphisms.Count,
    $identityChecks,
    $associativityChecks
)
Write-Output (
    'CHECK finite_automaton: PASS language=even_number_of_ones tests={0} accepted={1} rejected={2} results={3}' -f
    $dfaResults.Count,
    $acceptedCount,
    $rejectedCount,
    ($dfaResultLabels -join ',')
)
Write-Output 'SUMMARY checks=4 passed=4 failed=0'
