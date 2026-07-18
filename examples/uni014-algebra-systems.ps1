[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# These exhaustive checks concern only the fixed finite models named below.
# Successful output is a reproducibility check, not a proof of a general theorem.

$script:CheckCount = 0
$script:PassedCount = 0

function Write-Check {
    param(
        [string]$Name,
        [bool]$Passed,
        [string]$Detail
    )

    $script:CheckCount += 1
    if ($Passed) {
        $script:PassedCount += 1
        Write-Output ('CHECK {0}: PASS {1}' -f $Name, $Detail)
    }
    else {
        Write-Output ('CHECK {0}: FAIL {1}' -f $Name, $Detail)
    }
}

# A matrix in M_2(F_2) is encoded as a + 2b + 4c + 8d for [[a,b],[c,d]].
function Multiply-M2F2 {
    param(
        [int]$Left,
        [int]$Right
    )

    $a = $Left -band 1
    $b = ($Left -shr 1) -band 1
    $c = ($Left -shr 2) -band 1
    $d = ($Left -shr 3) -band 1
    $e = $Right -band 1
    $f = ($Right -shr 1) -band 1
    $g = ($Right -shr 2) -band 1
    $h = ($Right -shr 3) -band 1

    $p = (($a * $e + $b * $g) % 2)
    $q = (($a * $f + $b * $h) % 2)
    $r = (($c * $e + $d * $g) % 2)
    $s = (($c * $f + $d * $h) % 2)
    return [int]($p + 2 * $q + 4 * $r + 8 * $s)
}

function Test-MaskContains {
    param(
        [int]$Mask,
        [int]$Element
    )

    return (($Mask -band (1 -shl $Element)) -ne 0)
}

$m2f2Multiplication = [System.Array]::CreateInstance([int], 16, 16)
for ($x = 0; $x -lt 16; $x += 1) {
    for ($y = 0; $y -lt 16; $y += 1) {
        $m2f2Multiplication[$x, $y] = Multiply-M2F2 -Left $x -Right $y
    }
}

$twoSidedIdealMasks = [System.Collections.Generic.List[int]]::new()
for ($mask = 1; $mask -le 65535; $mask += 2) {
    $additivelyClosed = $true
    for ($x = 0; $x -lt 16 -and $additivelyClosed; $x += 1) {
        if (-not (Test-MaskContains -Mask $mask -Element $x)) {
            continue
        }
        for ($y = 0; $y -lt 16; $y += 1) {
            if (
                (Test-MaskContains -Mask $mask -Element $y) -and
                -not (Test-MaskContains -Mask $mask -Element ($x -bxor $y))
            ) {
                $additivelyClosed = $false
                break
            }
        }
    }
    if (-not $additivelyClosed) {
        continue
    }

    $isTwoSidedIdeal = $true
    for ($x = 0; $x -lt 16 -and $isTwoSidedIdeal; $x += 1) {
        if (-not (Test-MaskContains -Mask $mask -Element $x)) {
            continue
        }
        for ($r = 0; $r -lt 16; $r += 1) {
            $leftProduct = $m2f2Multiplication[$r, $x]
            $rightProduct = $m2f2Multiplication[$x, $r]
            if (
                -not (Test-MaskContains -Mask $mask -Element $leftProduct) -or
                -not (Test-MaskContains -Mask $mask -Element $rightProduct)
            ) {
                $isTwoSidedIdeal = $false
                break
            }
        }
    }
    if ($isTwoSidedIdeal) {
        $twoSidedIdealMasks.Add($mask)
    }
}

$m2f2Simple = (
    $twoSidedIdealMasks.Count -eq 2 -and
    $twoSidedIdealMasks.Contains(1) -and
    $twoSidedIdealMasks.Contains(65535)
)
Write-Check `
    -Name 'm2_f2_simple' `
    -Passed $m2f2Simple `
    -Detail ('two_sided_ideals={0}' -f $twoSidedIdealMasks.Count)

$upperTriangular = [System.Collections.Generic.List[int]]::new()
for ($x = 0; $x -lt 16; $x += 1) {
    if ((($x -shr 2) -band 1) -eq 0) {
        $upperTriangular.Add($x)
    }
}
$strictUpper = [int[]]@(0, 2)
$strictUpperSet = [System.Collections.Generic.HashSet[int]]::new()
foreach ($x in $strictUpper) {
    [void]$strictUpperSet.Add($x)
}

$strictUpperIsIdeal = $true
$strictUpperSquareZero = $true
foreach ($r in $upperTriangular) {
    foreach ($x in $strictUpper) {
        $leftProduct = $m2f2Multiplication[$r, $x]
        $rightProduct = $m2f2Multiplication[$x, $r]
        if (
            -not $strictUpperSet.Contains($leftProduct) -or
            -not $strictUpperSet.Contains($rightProduct)
        ) {
            $strictUpperIsIdeal = $false
        }
    }
}
foreach ($x in $strictUpper) {
    foreach ($y in $strictUpper) {
        if ($m2f2Multiplication[$x, $y] -ne 0) {
            $strictUpperSquareZero = $false
        }
    }
}

$cosetRepresentatives = [System.Collections.Generic.HashSet[int]]::new()
foreach ($x in $upperTriangular) {
    $representative = [Math]::Min($x, ($x -bxor 2))
    [void]$cosetRepresentatives.Add($representative)
}
$t2StrictUpperCheck = (
    $strictUpperIsIdeal -and
    $strictUpperSquareZero -and
    $cosetRepresentatives.Count -eq 4
)
Write-Check `
    -Name 't2_f2_strict_upper_ideal' `
    -Passed $t2StrictUpperCheck `
    -Detail ('ideal_size={0} square_zero={1} quotient_size={2}' -f 2, $strictUpperSquareZero.ToString().ToLowerInvariant(), $cosetRepresentatives.Count)

# For F_3, encode [[a,b],[c,d]] as a + 3b + 9c + 27d.
$order = 81
$entries = [System.Array]::CreateInstance([int], $order, 4)
for ($code = 0; $code -lt $order; $code += 1) {
    $remaining = $code
    for ($i = 0; $i -lt 4; $i += 1) {
        $entries[$code, $i] = $remaining % 3
        $remaining = [Math]::Floor($remaining / 3)
    }
}

$add3 = [System.Array]::CreateInstance([int], $order, $order)
$subtract3 = [System.Array]::CreateInstance([int], $order, $order)
$multiply3 = [System.Array]::CreateInstance([int], $order, $order)
for ($x = 0; $x -lt $order; $x += 1) {
    for ($y = 0; $y -lt $order; $y += 1) {
        $sumDigits = [int[]]@(
            (($entries[$x, 0] + $entries[$y, 0]) % 3),
            (($entries[$x, 1] + $entries[$y, 1]) % 3),
            (($entries[$x, 2] + $entries[$y, 2]) % 3),
            (($entries[$x, 3] + $entries[$y, 3]) % 3)
        )
        $differenceDigits = [int[]]@(
            (($entries[$x, 0] - $entries[$y, 0] + 3) % 3),
            (($entries[$x, 1] - $entries[$y, 1] + 3) % 3),
            (($entries[$x, 2] - $entries[$y, 2] + 3) % 3),
            (($entries[$x, 3] - $entries[$y, 3] + 3) % 3)
        )
        $add3[$x, $y] = (
            $sumDigits[0] +
            3 * $sumDigits[1] +
            9 * $sumDigits[2] +
            27 * $sumDigits[3]
        )
        $subtract3[$x, $y] = (
            $differenceDigits[0] +
            3 * $differenceDigits[1] +
            9 * $differenceDigits[2] +
            27 * $differenceDigits[3]
        )

        $a = $entries[$x, 0]
        $b = $entries[$x, 1]
        $c = $entries[$x, 2]
        $d = $entries[$x, 3]
        $e = $entries[$y, 0]
        $f = $entries[$y, 1]
        $g = $entries[$y, 2]
        $h = $entries[$y, 3]
        $p = ($a * $e + $b * $g) % 3
        $q = ($a * $f + $b * $h) % 3
        $r = ($c * $e + $d * $g) % 3
        $s = ($c * $f + $d * $h) % 3
        $multiply3[$x, $y] = $p + 3 * $q + 9 * $r + 27 * $s
    }
}

$scaleByTwo3 = [int[]]::new($order)
for ($x = 0; $x -lt $order; $x += 1) {
    $scaleByTwo3[$x] = (
        ((2 * $entries[$x, 0]) % 3) +
        3 * ((2 * $entries[$x, 1]) % 3) +
        9 * ((2 * $entries[$x, 2]) % 3) +
        27 * ((2 * $entries[$x, 3]) % 3)
    )
}

$commutator3 = [System.Array]::CreateInstance([int], $order, $order)
$jordanProduct3 = [System.Array]::CreateInstance([int], $order, $order)
for ($x = 0; $x -lt $order; $x += 1) {
    for ($y = 0; $y -lt $order; $y += 1) {
        $xy = $multiply3[$x, $y]
        $yx = $multiply3[$y, $x]
        $commutator3[$x, $y] = $subtract3[$xy, $yx]
        $jordanProduct3[$x, $y] = $scaleByTwo3[$add3[$xy, $yx]]
    }
}

$lieAlternating = $true
$lieJacobi = $true
for ($x = 0; $x -lt $order; $x += 1) {
    if ($commutator3[$x, $x] -ne 0) {
        $lieAlternating = $false
    }
    for ($y = 0; $y -lt $order -and $lieJacobi; $y += 1) {
        for ($z = 0; $z -lt $order; $z += 1) {
            $first = $commutator3[$x, $commutator3[$y, $z]]
            $second = $commutator3[$y, $commutator3[$z, $x]]
            $third = $commutator3[$z, $commutator3[$x, $y]]
            if ($add3[$add3[$first, $second], $third] -ne 0) {
                $lieJacobi = $false
                break
            }
        }
    }
}
Write-Check `
    -Name 'lie_jacobi_f3' `
    -Passed ($lieAlternating -and $lieJacobi) `
    -Detail ('matrices={0} triples={1}' -f $order, ($order * $order * $order))

$jordanCommutative = $true
$jordanIdentity = $true
for ($x = 0; $x -lt $order; $x += 1) {
    $xSquared = $jordanProduct3[$x, $x]
    for ($y = 0; $y -lt $order; $y += 1) {
        if ($jordanProduct3[$x, $y] -ne $jordanProduct3[$y, $x]) {
            $jordanCommutative = $false
        }
        $left = $jordanProduct3[$jordanProduct3[$xSquared, $y], $x]
        $right = $jordanProduct3[$xSquared, $jordanProduct3[$y, $x]]
        if ($left -ne $right) {
            $jordanIdentity = $false
        }
    }
}
Write-Check `
    -Name 'jordan_identity_f3' `
    -Passed ($jordanCommutative -and $jordanIdentity) `
    -Detail ('matrices={0} pairs={1}' -f $order, ($order * $order))

$latticeValid = $true
foreach ($x in 0, 1) {
    if ([Math]::Min($x, $x) -ne $x -or [Math]::Max($x, $x) -ne $x) {
        $latticeValid = $false
    }
    foreach ($y in 0, 1) {
        if (
            [Math]::Min($x, $y) -ne [Math]::Min($y, $x) -or
            [Math]::Max($x, $y) -ne [Math]::Max($y, $x) -or
            [Math]::Min($x, [Math]::Max($x, $y)) -ne $x -or
            [Math]::Max($x, [Math]::Min($x, $y)) -ne $x
        ) {
            $latticeValid = $false
        }
        foreach ($z in 0, 1) {
            if (
                [Math]::Min([Math]::Min($x, $y), $z) -ne [Math]::Min($x, [Math]::Min($y, $z)) -or
                [Math]::Max([Math]::Max($x, $y), $z) -ne [Math]::Max($x, [Math]::Max($y, $z))
            ) {
                $latticeValid = $false
            }
        }
    }
}
Write-Check `
    -Name 'two_element_lattice_identities' `
    -Passed $latticeValid `
    -Detail 'elements=2 assignments=8'

$failedCount = $script:CheckCount - $script:PassedCount
Write-Output (
    'SUMMARY checks={0} passed={1} failed={2}' -f
    $script:CheckCount,
    $script:PassedCount,
    $failedCount
)

if ($failedCount -ne 0) {
    exit 1
}
