[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# These exhaustive checks concern only the fixed finite models named below.
# Successful output is a reproducibility check, not a proof of a general theorem.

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

function Add-GF8 {
    param(
        [int]$Left,
        [int]$Right
    )

    return ($Left -bxor $Right)
}

function Multiply-GF8 {
    param(
        [int]$Left,
        [int]$Right
    )

    # Bit abc represents a*x^2 + b*x + c over F_2.  Reduction uses
    # x^3 + x + 1, represented by binary 1011.
    $a = $Left
    $b = $Right
    $product = 0
    while ($b -gt 0) {
        if (($b -band 1) -ne 0) {
            $product = $product -bxor $a
        }
        $b = $b -shr 1
        $a = $a -shl 1
        if (($a -band 8) -ne 0) {
            $a = $a -bxor 11
        }
    }
    return ($product -band 7)
}

function Get-GF8Power {
    param(
        [int]$Base,
        [int]$Exponent
    )

    if ($Exponent -lt 0) {
        throw 'This fixed checker accepts only nonnegative exponents.'
    }

    $result = 1
    $factor = $Base
    $remaining = $Exponent
    while ($remaining -gt 0) {
        if (($remaining -band 1) -ne 0) {
            $result = Multiply-GF8 -Left $result -Right $factor
        }
        $factor = Multiply-GF8 -Left $factor -Right $factor
        $remaining = $remaining -shr 1
    }
    return $result
}

function Compose-Permutation {
    param(
        [int[]]$Left,
        [int[]]$Right
    )

    return [int[]]@(
        $Left[$Right[0]],
        $Left[$Right[1]],
        $Left[$Right[2]]
    )
}

function Get-PermutationPower {
    param(
        [int[]]$Permutation,
        [int]$Exponent
    )

    $result = [int[]]@(0, 1, 2)
    for ($step = 0; $step -lt $Exponent; $step++) {
        $result = Compose-Permutation `
            -Left $Permutation `
            -Right $result
    }
    return $result
}

function Get-PermutationKey {
    param([int[]]$Permutation)

    return ($Permutation -join '')
}

$totalChecks = 4
$passedChecks = 0

try {
    $inverseChecks = 0
    for ($left = 0; $left -lt 8; $left++) {
        Assert-Equal `
            -Actual (Add-GF8 -Left $left -Right 0) `
            -Expected $left `
            -Label 'additive identity in the fixed GF(8) table'
        Assert-Equal `
            -Actual (Add-GF8 -Left $left -Right $left) `
            -Expected 0 `
            -Label 'additive inverse in characteristic two'
        Assert-Equal `
            -Actual (Multiply-GF8 -Left $left -Right 1) `
            -Expected $left `
            -Label 'multiplicative identity in the fixed GF(8) table'
        for ($right = 0; $right -lt 8; $right++) {
            $sum = Add-GF8 -Left $left -Right $right
            $product = Multiply-GF8 -Left $left -Right $right
            Assert-True `
                -Condition ($sum -ge 0 -and $sum -lt 8) `
                -Label 'closure of addition in the fixed GF(8) table'
            Assert-True `
                -Condition ($product -ge 0 -and $product -lt 8) `
                -Label 'closure of multiplication in the fixed GF(8) table'
            Assert-Equal `
                -Actual $sum `
                -Expected (Add-GF8 -Left $right -Right $left) `
                -Label 'commutativity of addition in the fixed GF(8) table'
            Assert-Equal `
                -Actual $product `
                -Expected (Multiply-GF8 -Left $right -Right $left) `
                -Label 'commutativity of multiplication in the fixed GF(8) table'
            for ($third = 0; $third -lt 8; $third++) {
                Assert-Equal `
                    -Actual (Add-GF8 `
                        -Left (Add-GF8 -Left $left -Right $right) `
                        -Right $third) `
                    -Expected (Add-GF8 `
                        -Left $left `
                        -Right (Add-GF8 -Left $right -Right $third)) `
                    -Label 'associativity of addition in the fixed GF(8) table'
                Assert-Equal `
                    -Actual (Multiply-GF8 `
                        -Left (Multiply-GF8 -Left $left -Right $right) `
                        -Right $third) `
                    -Expected (Multiply-GF8 `
                        -Left $left `
                        -Right (Multiply-GF8 -Left $right -Right $third)) `
                    -Label 'associativity of multiplication in the fixed GF(8) table'
                Assert-Equal `
                    -Actual (Multiply-GF8 `
                        -Left $left `
                        -Right (Add-GF8 -Left $right -Right $third)) `
                    -Expected (Add-GF8 `
                        -Left (Multiply-GF8 -Left $left -Right $right) `
                        -Right (Multiply-GF8 -Left $left -Right $third)) `
                    -Label 'distributivity in the fixed GF(8) table'
            }
        }
    }
    for ($element = 1; $element -lt 8; $element++) {
        $inverses = @(
            1..7 |
                Where-Object {
                    (Multiply-GF8 `
                        -Left $element `
                        -Right $_) -eq 1
                }
        )
        Assert-Equal `
            -Actual $inverses.Count `
            -Expected 1 `
            -Label ('unique inverse in GF(8) for element {0}' -f $element)
        $inverseChecks++
    }

    $alphaPowers = [int[]]@(
        0..6 |
            ForEach-Object {
                Get-GF8Power -Base 2 -Exponent $_
            }
    )
    Assert-Equal `
        -Actual (($alphaPowers | Sort-Object -Unique) -join ',') `
        -Expected '1,2,3,4,5,6,7' `
        -Label 'the fixed element x generates the nonzero multiplicative group'

    Write-Output (
        'CHECK gf8_field: PASS scope=exhaustive_tables modulus=x^3+x+1 elements=8 inverse_checks={0} primitive_powers={1}' -f
        $inverseChecks,
        ($alphaPowers -join ',')
    )
    $passedChecks++

    $fixedByFrobenius = @()
    $traceCounts = @{ 0 = 0; 1 = 0 }
    for ($element = 0; $element -lt 8; $element++) {
        $square = Get-GF8Power -Base $element -Exponent 2
        $fourth = Get-GF8Power -Base $element -Exponent 4
        $eighth = Get-GF8Power -Base $element -Exponent 8
        Assert-Equal `
            -Actual $eighth `
            -Expected $element `
            -Label ('x^8=x in the fixed GF(8), element {0}' -f $element)

        if ($square -eq $element) {
            $fixedByFrobenius += $element
        }

        $trace = Add-GF8 `
            -Left (Add-GF8 -Left $element -Right $square) `
            -Right $fourth
        Assert-True `
            -Condition ($trace -in @(0, 1)) `
            -Label ('trace lands in GF(2), element {0}' -f $element)
        $traceCounts[$trace]++

        if ($element -ne 0) {
            $norm = Multiply-GF8 `
                -Left (Multiply-GF8 -Left $element -Right $square) `
                -Right $fourth
            Assert-Equal `
                -Actual $norm `
                -Expected 1 `
                -Label ('norm of a nonzero GF(8) element, element {0}' -f $element)
        }
    }
    Assert-Equal `
        -Actual ($fixedByFrobenius -join ',') `
        -Expected '0,1' `
        -Label 'fixed field of Frobenius in the fixed GF(8)'
    Assert-Equal `
        -Actual $traceCounts[0] `
        -Expected 4 `
        -Label 'zero trace fibre size in GF(8)'
    Assert-Equal `
        -Actual $traceCounts[1] `
        -Expected 4 `
        -Label 'one trace fibre size in GF(8)'

    Write-Output (
        'CHECK gf8_frobenius: PASS scope=all_8_elements fixed={0} trace_zero={1} trace_one={2} nonzero_norm=1' -f
        ($fixedByFrobenius -join ','),
        $traceCounts[0],
        $traceCounts[1]
    )
    $passedChecks++

    $identity = [int[]]@(0, 1, 2)
    $rotation = [int[]]@(1, 2, 0)
    $conjugation = [int[]]@(0, 2, 1)
    Assert-Equal `
        -Actual (Get-PermutationKey `
            -Permutation (Get-PermutationPower `
                -Permutation $rotation `
                -Exponent 3)) `
        -Expected (Get-PermutationKey -Permutation $identity) `
        -Label 'r^3=1 on the three roots'
    Assert-Equal `
        -Actual (Get-PermutationKey `
            -Permutation (Get-PermutationPower `
                -Permutation $conjugation `
                -Exponent 2)) `
        -Expected (Get-PermutationKey -Permutation $identity) `
        -Label 's^2=1 on the three roots'

    $srs = Compose-Permutation `
        -Left $conjugation `
        -Right (Compose-Permutation `
            -Left $rotation `
            -Right $conjugation)
    $rotationInverse = Get-PermutationPower `
        -Permutation $rotation `
        -Exponent 2
    Assert-Equal `
        -Actual (Get-PermutationKey -Permutation $srs) `
        -Expected (Get-PermutationKey -Permutation $rotationInverse) `
        -Label 'srs=r inverse on the three roots'

    $generated = @{}
    for ($rPower = 0; $rPower -lt 3; $rPower++) {
        $rPart = Get-PermutationPower `
            -Permutation $rotation `
            -Exponent $rPower
        foreach ($sPower in 0..1) {
            $sPart = Get-PermutationPower `
                -Permutation $conjugation `
                -Exponent $sPower
            $element = Compose-Permutation `
                -Left $rPart `
                -Right $sPart
            $generated[(Get-PermutationKey -Permutation $element)] = $true
        }
    }
    Assert-Equal `
        -Actual $generated.Count `
        -Expected 6 `
        -Label 'six permutations generated by r and s'

    Write-Output (
        'CHECK cubic_root_symmetry: PASS scope=three_root_permutations relations=r3_s2_srs generated={0} group=S3' -f
        $generated.Count
    )
    $passedChecks++

    $coefficientValues = [int[]]@(-1, 0, 1)
    $signActions = [ordered]@{
        identity = [int[]]@(1, 1, 1, 1)
        sigma = [int[]]@(1, -1, 1, -1)
        tau = [int[]]@(1, 1, -1, -1)
        sigma_tau = [int[]]@(1, -1, -1, 1)
    }
    $fixedCounts = @{}
    foreach ($actionName in $signActions.Keys) {
        $signs = $signActions[$actionName]
        $fixed = 0
        foreach ($c0 in $coefficientValues) {
            foreach ($c1 in $coefficientValues) {
                foreach ($c2 in $coefficientValues) {
                    foreach ($c3 in $coefficientValues) {
                        $coefficients = [int[]]@($c0, $c1, $c2, $c3)
                        $isFixed = $true
                        for ($index = 0; $index -lt 4; $index++) {
                            if (
                                $coefficients[$index] * $signs[$index] -ne
                                $coefficients[$index]
                            ) {
                                $isFixed = $false
                                break
                            }
                        }
                        if ($isFixed) {
                            $fixed++
                        }
                    }
                }
            }
        }
        $fixedCounts[$actionName] = $fixed
    }
    Assert-Equal `
        -Actual $fixedCounts.identity `
        -Expected 81 `
        -Label 'identity fixes all coefficient samples'
    Assert-Equal `
        -Actual $fixedCounts.sigma `
        -Expected 9 `
        -Label 'sigma fixed samples model Q(sqrt(3))'
    Assert-Equal `
        -Actual $fixedCounts.tau `
        -Expected 9 `
        -Label 'tau fixed samples model Q(sqrt(2))'
    Assert-Equal `
        -Actual $fixedCounts.sigma_tau `
        -Expected 9 `
        -Label 'sigma tau fixed samples model Q(sqrt(6))'

    Write-Output (
        'CHECK biquadratic_fixed_fields: PASS scope=coefficients_-1_0_1 basis=1_sqrt2_sqrt3_sqrt6 identity={0} sigma={1} tau={2} sigma_tau={3}' -f
        $fixedCounts.identity,
        $fixedCounts.sigma,
        $fixedCounts.tau,
        $fixedCounts.sigma_tau
    )
    $passedChecks++

    Write-Output (
        'SUMMARY checks={0} passed={1} failed=0' -f
        $totalChecks,
        $passedChecks
    )
}
catch {
    $message = $_.Exception.Message -replace '\r?\n', ' '
    Write-Output ('CHECK failure: FAIL message={0}' -f $message)
    Write-Output (
        'SUMMARY checks={0} passed={1} failed=1' -f
        $totalChecks,
        $passedChecks
    )
    exit 1
}
