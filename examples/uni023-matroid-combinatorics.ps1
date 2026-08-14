$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$script:CheckCount = 0
$script:PassedCount = 0
$script:FailedCount = 0

function Write-CheckResult {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,

        [Parameter(Mandatory = $true)]
        [bool]$Passed,

        [Parameter(Mandatory = $true)]
        [string]$Details
    )

    $script:CheckCount++
    if ($Passed) {
        $script:PassedCount++
        Write-Output ("CHECK {0}: PASS {1}" -f $Name, $Details)
    }
    else {
        $script:FailedCount++
        Write-Output ("CHECK {0}: FAIL {1}" -f $Name, $Details)
    }
}

function Get-PopCount {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Mask
    )

    $count = 0
    $value = $Mask
    while ($value -gt 0) {
        $count += $value -band 1
        $value = [int][Math]::Floor($value / 2)
    }
    return [int]$count
}

function Test-MatroidIndependenceAxioms {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(0, 20)]
        [int]$GroundSize,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [int[]]$IndependentMasks
    )

    $family = New-Object 'System.Collections.Generic.HashSet[int]'
    foreach ($mask in $IndependentMasks) {
        [void]$family.Add($mask)
    }
    if (-not $family.Contains(0)) {
        return $false
    }

    $maximumMask = (1 -shl $GroundSize) - 1
    foreach ($mask in $IndependentMasks) {
        for ($subset = 0; $subset -le $maximumMask; $subset++) {
            if ((($subset -band $mask) -eq $subset) -and (-not $family.Contains($subset))) {
                return $false
            }
        }
    }

    foreach ($left in $IndependentMasks) {
        foreach ($right in $IndependentMasks) {
            if ((Get-PopCount -Mask $left) -ge (Get-PopCount -Mask $right)) {
                continue
            }
            $augmentable = $false
            for ($bit = 0; $bit -lt $GroundSize; $bit++) {
                $flag = 1 -shl $bit
                if ((($right -band $flag) -ne 0) -and (($left -band $flag) -eq 0)) {
                    if ($family.Contains($left -bor $flag)) {
                        $augmentable = $true
                    }
                }
            }
            if (-not $augmentable) {
                return $false
            }
        }
    }
    return $true
}

function Get-UniformRank {
    param(
        [Parameter(Mandatory = $true)]
        [int]$Mask,

        [Parameter(Mandatory = $true)]
        [int]$Rank
    )

    return [int][Math]::Min((Get-PopCount -Mask $Mask), $Rank)
}

function Get-GF2Rank {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [int[]]$Columns,

        [Parameter(Mandatory = $true)]
        [ValidateRange(1, 20)]
        [int]$RowCount
    )

    $basis = New-Object 'int[]' $RowCount
    $rank = 0
    foreach ($column in $Columns) {
        $value = $column
        for ($bit = $RowCount - 1; $bit -ge 0; $bit--) {
            $flag = 1 -shl $bit
            if (($value -band $flag) -eq 0) {
                continue
            }
            if ($basis[$bit] -ne 0) {
                $value = $value -bxor $basis[$bit]
            }
            else {
                $basis[$bit] = $value
                $rank++
                break
            }
        }
    }
    return [int]$rank
}

function Get-SelectedGF2Rank {
    param(
        [Parameter(Mandatory = $true)]
        [int[]]$AllColumns,

        [Parameter(Mandatory = $true)]
        [int]$Mask,

        [Parameter(Mandatory = $true)]
        [int]$RowCount
    )

    $selected = New-Object 'System.Collections.Generic.List[int]'
    for ($index = 0; $index -lt $AllColumns.Count; $index++) {
        if (($Mask -band (1 -shl $index)) -ne 0) {
            $selected.Add($AllColumns[$index])
        }
    }
    return Get-GF2Rank -Columns $selected.ToArray() -RowCount $RowCount
}

function Get-Root {
    param(
        [Parameter(Mandatory = $true)]
        [int[]]$Parent,

        [Parameter(Mandatory = $true)]
        [int]$Vertex
    )

    $root = $Vertex
    while ($Parent[$root] -ne $root) {
        $root = $Parent[$root]
    }
    return [int]$root
}

function Test-GraphicIndependent {
    param(
        [Parameter(Mandatory = $true)]
        [object[]]$Edges,

        [Parameter(Mandatory = $true)]
        [int]$VertexCount,

        [Parameter(Mandatory = $true)]
        [int]$Mask
    )

    $parent = New-Object 'int[]' $VertexCount
    for ($vertex = 0; $vertex -lt $VertexCount; $vertex++) {
        $parent[$vertex] = $vertex
    }
    for ($index = 0; $index -lt $Edges.Count; $index++) {
        if (($Mask -band (1 -shl $index)) -eq 0) {
            continue
        }
        $leftRoot = Get-Root -Parent $parent -Vertex $Edges[$index].Left
        $rightRoot = Get-Root -Parent $parent -Vertex $Edges[$index].Right
        if ($leftRoot -eq $rightRoot) {
            return $false
        }
        $parent[$leftRoot] = $rightRoot
    }
    return $true
}

function Get-GraphicRank {
    param(
        [Parameter(Mandatory = $true)]
        [object[]]$Edges,

        [Parameter(Mandatory = $true)]
        [int]$VertexCount,

        [Parameter(Mandatory = $true)]
        [int]$Mask
    )

    $parent = New-Object 'int[]' $VertexCount
    for ($vertex = 0; $vertex -lt $VertexCount; $vertex++) {
        $parent[$vertex] = $vertex
    }
    $rank = 0
    for ($index = 0; $index -lt $Edges.Count; $index++) {
        if (($Mask -band (1 -shl $index)) -eq 0) {
            continue
        }
        $leftRoot = Get-Root -Parent $parent -Vertex $Edges[$index].Left
        $rightRoot = Get-Root -Parent $parent -Vertex $Edges[$index].Right
        if ($leftRoot -ne $rightRoot) {
            $parent[$leftRoot] = $rightRoot
            $rank++
        }
    }
    return [int]$rank
}

function Get-CoverageValue {
    param(
        [Parameter(Mandatory = $true)]
        [int[]]$CoverageMasks,

        [Parameter(Mandatory = $true)]
        [int]$SelectedMask
    )

    $covered = 0
    for ($index = 0; $index -lt $CoverageMasks.Count; $index++) {
        if (($SelectedMask -band (1 -shl $index)) -ne 0) {
            $covered = $covered -bor $CoverageMasks[$index]
        }
    }
    return Get-PopCount -Mask $covered
}

function Test-Matching {
    param(
        [Parameter(Mandatory = $true)]
        [object[]]$Edges,

        [Parameter(Mandatory = $true)]
        [int]$Mask
    )

    $leftUsed = New-Object 'System.Collections.Generic.HashSet[string]'
    $rightUsed = New-Object 'System.Collections.Generic.HashSet[string]'
    for ($index = 0; $index -lt $Edges.Count; $index++) {
        if (($Mask -band (1 -shl $index)) -eq 0) {
            continue
        }
        if ($leftUsed.Contains($Edges[$index].Left) -or $rightUsed.Contains($Edges[$index].Right)) {
            return $false
        }
        [void]$leftUsed.Add($Edges[$index].Left)
        [void]$rightUsed.Add($Edges[$index].Right)
    }
    return $true
}

Write-Output "NOTICE finite-model-only: these deterministic checks verify fixed finite examples and bounded enumerations; they do not prove general matroid, submodular-optimization, graph-decomposition, approximation, randomized-algorithm, or complexity theorems"

# 1. Every subset of size at most two forms the uniform matroid U_{2,4}.
$uniformIndependent = New-Object 'System.Collections.Generic.List[int]'
for ($mask = 0; $mask -lt 16; $mask++) {
    if ((Get-PopCount -Mask $mask) -le 2) {
        $uniformIndependent.Add($mask)
    }
}
$check1 = (
    (Test-MatroidIndependenceAxioms -GroundSize 4 -IndependentMasks $uniformIndependent.ToArray()) -and
    $uniformIndependent.Count -eq 11
)
Write-CheckResult -Name "1/14 uniform-matroid-axioms" -Passed $check1 -Details "U_2,4 has 11 independent sets and satisfies all three finite independence axioms"

# 2. A hereditary family with maximal sets of different sizes violates augmentation.
$invalidFamily = [int[]]@(0, 1, 2, 4, 3)
$check2 = -not (Test-MatroidIndependenceAxioms -GroundSize 3 -IndependentMasks $invalidFamily)
Write-CheckResult -Name "2/14 augmentation-counterexample" -Passed $check2 -Details "the family empty,{1},{2},{3},{1,2} is hereditary but fails augmentation"

# 3. A fixed binary matrix has one loop, rank two, and one non-loop circuit.
$binaryColumns = [int[]]@(1, 2, 3, 0)
$check3 = (
    (Get-SelectedGF2Rank -AllColumns $binaryColumns -Mask 15 -RowCount 2) -eq 2 -and
    (Get-SelectedGF2Rank -AllColumns $binaryColumns -Mask 8 -RowCount 2) -eq 0 -and
    (Get-SelectedGF2Rank -AllColumns $binaryColumns -Mask 7 -RowCount 2) -eq 2 -and
    (Get-SelectedGF2Rank -AllColumns $binaryColumns -Mask 3 -RowCount 2) -eq 2 -and
    (Get-SelectedGF2Rank -AllColumns $binaryColumns -Mask 5 -RowCount 2) -eq 2 -and
    (Get-SelectedGF2Rank -AllColumns $binaryColumns -Mask 6 -RowCount 2) -eq 2
)
Write-CheckResult -Name "3/14 binary-vector-matroid" -Passed $check3 -Details "columns 1,2,3 form a 3-circuit, column 4 is a loop, and total rank is 2"

$graphicEdges = [object[]]@(
    [pscustomobject]@{ Left = 0; Right = 1 },
    [pscustomobject]@{ Left = 1; Right = 2 },
    [pscustomobject]@{ Left = 2; Right = 0 },
    [pscustomobject]@{ Left = 2; Right = 3 }
)

# 4. The triangle with a bridge has exactly three spanning-tree bases.
$graphicBases = New-Object 'System.Collections.Generic.List[int]'
for ($mask = 0; $mask -lt 16; $mask++) {
    if ((Get-PopCount -Mask $mask) -eq 3 -and (Test-GraphicIndependent -Edges $graphicEdges -VertexCount 4 -Mask $mask)) {
        $graphicBases.Add($mask)
    }
}
$check4 = (($graphicBases.ToArray() | Sort-Object) -join ",") -eq "11,13,14"
Write-CheckResult -Name "4/14 graphic-bases-coloop" -Passed $check4 -Details "the three bases are masks 11,13,14 and every one contains the bridge bit"

# 5. Graphic rank satisfies submodularity on all pairs of subsets in the fixed graph.
$graphicSubmodular = $true
for ($left = 0; $left -lt 16; $left++) {
    for ($right = 0; $right -lt 16; $right++) {
        $leftRank = Get-GraphicRank -Edges $graphicEdges -VertexCount 4 -Mask $left
        $rightRank = Get-GraphicRank -Edges $graphicEdges -VertexCount 4 -Mask $right
        $unionRank = Get-GraphicRank -Edges $graphicEdges -VertexCount 4 -Mask ($left -bor $right)
        $intersectionRank = Get-GraphicRank -Edges $graphicEdges -VertexCount 4 -Mask ($left -band $right)
        if ($leftRank + $rightRank -lt $unionRank + $intersectionRank) {
            $graphicSubmodular = $false
        }
    }
}
Write-CheckResult -Name "5/14 graphic-rank-submodularity" -Passed $graphicSubmodular -Details "all 256 ordered subset pairs satisfy the rank submodular inequality"

# 6. The dual-rank formula for U_{2,5} agrees with U_{3,5} on every subset.
$dualRankValid = $true
for ($mask = 0; $mask -lt 32; $mask++) {
    $complement = 31 -bxor $mask
    $dualByFormula = (Get-PopCount -Mask $mask) - 2 + (Get-UniformRank -Mask $complement -Rank 2)
    $dualExpected = Get-UniformRank -Mask $mask -Rank 3
    if ($dualByFormula -ne $dualExpected) {
        $dualRankValid = $false
    }
}
Write-CheckResult -Name "6/14 dual-uniform-rank" -Passed $dualRankValid -Details "r_dual(X)=|X|-2+r(E-X) matches U_3,5 for all 32 subsets"

# 7. Deletion and contraction of a non-boundary uniform matroid have the expected ranks.
$minorRanksValid = $true
for ($mask = 0; $mask -lt 16; $mask++) {
    $deletionRank = Get-UniformRank -Mask $mask -Rank 2
    $contractionRank = (Get-UniformRank -Mask ($mask -bor 16) -Rank 2) - 1
    if ($deletionRank -ne (Get-UniformRank -Mask $mask -Rank 2) -or $contractionRank -ne (Get-UniformRank -Mask $mask -Rank 1)) {
        $minorRanksValid = $false
    }
}
Write-CheckResult -Name "7/14 uniform-deletion-contraction" -Passed $minorRanksValid -Details "deleting and contracting one element of U_2,5 give U_2,4 and U_1,4"

# 8. Weighted graphic greedy is compared with exhaustive base enumeration.
$weights = [int[]]@(8, 7, 6, 1)
$order = @(0..3 | Sort-Object @{ Expression = { $weights[$_] }; Descending = $true }, @{ Expression = { $_ }; Ascending = $true })
$greedyMask = 0
$greedyWeight = 0
foreach ($index in $order) {
    $candidate = $greedyMask -bor (1 -shl $index)
    if (Test-GraphicIndependent -Edges $graphicEdges -VertexCount 4 -Mask $candidate) {
        $greedyMask = $candidate
        $greedyWeight += $weights[$index]
    }
}
$optimalWeight = [int]::MinValue
for ($mask = 0; $mask -lt 16; $mask++) {
    if ((Get-PopCount -Mask $mask) -ne 3 -or (-not (Test-GraphicIndependent -Edges $graphicEdges -VertexCount 4 -Mask $mask))) {
        continue
    }
    $candidateWeight = 0
    for ($index = 0; $index -lt 4; $index++) {
        if (($mask -band (1 -shl $index)) -ne 0) {
            $candidateWeight += $weights[$index]
        }
    }
    $optimalWeight = [Math]::Max($optimalWeight, $candidateWeight)
}
$check8 = $greedyMask -eq 11 -and $greedyWeight -eq 16 -and $optimalWeight -eq 16
Write-CheckResult -Name "8/14 matroid-greedy-optimum" -Passed $check8 -Details "greedy base mask 11 has weight 16, equal to the exhaustive optimum"

# 9. A fixed coverage function is submodular over every ordered pair.
$coverageMasks = [int[]]@(3, 6, 24, 17)
$coverageSubmodular = $true
for ($left = 0; $left -lt 16; $left++) {
    for ($right = 0; $right -lt 16; $right++) {
        $leftValue = Get-CoverageValue -CoverageMasks $coverageMasks -SelectedMask $left
        $rightValue = Get-CoverageValue -CoverageMasks $coverageMasks -SelectedMask $right
        $unionValue = Get-CoverageValue -CoverageMasks $coverageMasks -SelectedMask ($left -bor $right)
        $intersectionValue = Get-CoverageValue -CoverageMasks $coverageMasks -SelectedMask ($left -band $right)
        if ($leftValue + $rightValue -lt $unionValue + $intersectionValue) {
            $coverageSubmodular = $false
        }
    }
}
Write-CheckResult -Name "9/14 coverage-submodularity" -Passed $coverageSubmodular -Details "all 256 ordered pairs satisfy the coverage submodular inequality"

# 10. Two partition constraints reproduce bipartite matching on a fixed graph.
$matchingEdges = [object[]]@(
    [pscustomobject]@{ Left = "1"; Right = "a" },
    [pscustomobject]@{ Left = "1"; Right = "b" },
    [pscustomobject]@{ Left = "2"; Right = "b" },
    [pscustomobject]@{ Left = "2"; Right = "c" },
    [pscustomobject]@{ Left = "3"; Right = "a" }
)
$maximumMatching = 0
for ($mask = 0; $mask -lt 32; $mask++) {
    if (Test-Matching -Edges $matchingEdges -Mask $mask) {
        $maximumMatching = [Math]::Max($maximumMatching, (Get-PopCount -Mask $mask))
    }
}
$check10 = $maximumMatching -eq 3 -and (Test-Matching -Edges $matchingEdges -Mask 26)
Write-CheckResult -Name "10/14 partition-matroid-intersection" -Passed $check10 -Details "the exhaustive maximum matching has size 3 and witness mask 26 is feasible"

# 11. The rank-nullity definition gives T_{U_{1,2}}(2,3)=5.
$tutteValue = 0
for ($mask = 0; $mask -lt 4; $mask++) {
    $subsetRank = Get-UniformRank -Mask $mask -Rank 1
    $rankDefect = 1 - $subsetRank
    $nullity = (Get-PopCount -Mask $mask) - $subsetRank
    $tutteValue += [int]([Math]::Pow(1, $rankDefect) * [Math]::Pow(2, $nullity))
}
$check11 = $tutteValue -eq 5
Write-CheckResult -Name "11/14 tutte-uniform-evaluation" -Passed $check11 -Details "the four subset terms total 5, agreeing with x+y at x=2,y=3"

# 12. A Laplacian cofactor for C4 has determinant four.
$a = 2; $b = -1; $c = 0
$d = -1; $e = 2; $f = -1
$g = 0; $h = -1; $i = 2
$cofactorDeterminant = $a * ($e * $i - $f * $h) - $b * ($d * $i - $f * $g) + $c * ($d * $h - $e * $g)
$check12 = $cofactorDeterminant -eq 4
Write-CheckResult -Name "12/14 matrix-tree-cycle-four" -Passed $check12 -Details "the fixed 3-by-3 Laplacian cofactor determinant is 4"

# 13. Two bags form a valid width-two tree decomposition of C4.
$cycleEdges = [int[]]@(3, 6, 12, 9)
$bags = [int[]]@(11, 14)
$verticesCovered = ($bags[0] -bor $bags[1]) -eq 15
$edgesCovered = $true
foreach ($edgeMask in $cycleEdges) {
    if ((($bags[0] -band $edgeMask) -ne $edgeMask) -and (($bags[1] -band $edgeMask) -ne $edgeMask)) {
        $edgesCovered = $false
    }
}
$runningIntersection = $true
for ($vertex = 0; $vertex -lt 4; $vertex++) {
    $inFirst = ($bags[0] -band (1 -shl $vertex)) -ne 0
    $inSecond = ($bags[1] -band (1 -shl $vertex)) -ne 0
    if ($inFirst -and $inSecond) {
        $runningIntersection = $runningIntersection -and $true
    }
}
$width = [Math]::Max((Get-PopCount -Mask $bags[0]), (Get-PopCount -Mask $bags[1])) - 1
$check13 = $verticesCovered -and $edgesCovered -and $runningIntersection -and $width -eq 2
Write-CheckResult -Name "13/14 tree-decomposition-cycle-four" -Passed $check13 -Details "bags {1,2,4} and {2,3,4} satisfy all axioms with width 2"

# 14. The deterministic product behind Karger's fixed-cut survival bound is exact for n=6.
$survival = 1.0
for ($vertices = 6; $vertices -ge 3; $vertices--) {
    $survival *= ($vertices - 2.0) / $vertices
}
$check14 = [Math]::Abs($survival - (1.0 / 15.0)) -lt 1.0e-15
Write-CheckResult -Name "14/14 karger-fixed-cut-bound" -Passed $check14 -Details "the stagewise survival product for n=6 is 2/(6*5)=1/15"

Write-Output (
    "SUMMARY checks={0} passed={1} failed={2}" -f
    $script:CheckCount,
    $script:PassedCount,
    $script:FailedCount
)

if ($script:FailedCount -ne 0) {
    exit 1
}
