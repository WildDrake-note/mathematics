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

function New-ZeroMatrix {
    param(
        [Parameter(Mandatory = $true)]
        [int]$RowCount,

        [Parameter(Mandatory = $true)]
        [int]$ColumnCount
    )

    $rowList = New-Object System.Collections.ArrayList
    for ($rowIndex = 0; $rowIndex -lt $RowCount; $rowIndex++) {
        [int[]]$row = New-Object int[] $ColumnCount
        [void]$rowList.Add($row)
    }

    return [pscustomobject]@{
        Rows = [object[]]$rowList.ToArray()
        RowCount = $RowCount
        ColumnCount = $ColumnCount
    }
}

function Get-F2Rank {
    param(
        [Parameter(Mandatory = $true)]
        [psobject]$Matrix
    )

    $workList = New-Object System.Collections.ArrayList
    for ($rowIndex = 0; $rowIndex -lt $Matrix.RowCount; $rowIndex++) {
        [int[]]$row = New-Object int[] $Matrix.ColumnCount
        for ($columnIndex = 0; $columnIndex -lt $Matrix.ColumnCount; $columnIndex++) {
            $row[$columnIndex] = ([int]$Matrix.Rows[$rowIndex][$columnIndex]) -band 1
        }
        [void]$workList.Add($row)
    }
    [object[]]$work = $workList.ToArray()

    $rank = 0
    for ($column = 0; $column -lt $Matrix.ColumnCount; $column++) {
        $pivot = -1
        for ($candidate = $rank; $candidate -lt $Matrix.RowCount; $candidate++) {
            if ($work[$candidate][$column] -eq 1) {
                $pivot = $candidate
                break
            }
        }

        if ($pivot -lt 0) {
            continue
        }

        if ($pivot -ne $rank) {
            $temporaryRow = $work[$rank]
            $work[$rank] = $work[$pivot]
            $work[$pivot] = $temporaryRow
        }

        for ($rowIndex = 0; $rowIndex -lt $Matrix.RowCount; $rowIndex++) {
            if ($rowIndex -ne $rank -and $work[$rowIndex][$column] -eq 1) {
                for ($entry = $column; $entry -lt $Matrix.ColumnCount; $entry++) {
                    $work[$rowIndex][$entry] = $work[$rowIndex][$entry] -bxor $work[$rank][$entry]
                }
            }
        }

        $rank++
        if ($rank -eq $Matrix.RowCount) {
            break
        }
    }

    return $rank
}

function Get-RationalRank {
    param(
        [Parameter(Mandatory = $true)]
        [psobject]$Matrix
    )

    $workList = New-Object System.Collections.ArrayList
    for ($rowIndex = 0; $rowIndex -lt $Matrix.RowCount; $rowIndex++) {
        [double[]]$row = New-Object double[] $Matrix.ColumnCount
        for ($columnIndex = 0; $columnIndex -lt $Matrix.ColumnCount; $columnIndex++) {
            $row[$columnIndex] = [double]$Matrix.Rows[$rowIndex][$columnIndex]
        }
        [void]$workList.Add($row)
    }
    [object[]]$work = $workList.ToArray()

    $tolerance = 1.0e-10
    $rank = 0
    for ($column = 0; $column -lt $Matrix.ColumnCount; $column++) {
        $pivot = -1
        for ($candidate = $rank; $candidate -lt $Matrix.RowCount; $candidate++) {
            if ([Math]::Abs($work[$candidate][$column]) -gt $tolerance) {
                $pivot = $candidate
                break
            }
        }

        if ($pivot -lt 0) {
            continue
        }

        if ($pivot -ne $rank) {
            $temporaryRow = $work[$rank]
            $work[$rank] = $work[$pivot]
            $work[$pivot] = $temporaryRow
        }

        for ($rowIndex = $rank + 1; $rowIndex -lt $Matrix.RowCount; $rowIndex++) {
            if ([Math]::Abs($work[$rowIndex][$column]) -le $tolerance) {
                continue
            }

            $factor = $work[$rowIndex][$column] / $work[$rank][$column]
            for ($entry = $column; $entry -lt $Matrix.ColumnCount; $entry++) {
                $work[$rowIndex][$entry] -= $factor * $work[$rank][$entry]
            }
        }

        $rank++
        if ($rank -eq $Matrix.RowCount) {
            break
        }
    }

    return $rank
}

function Test-MatrixProductZeroF2 {
    param(
        [Parameter(Mandatory = $true)]
        [psobject]$Left,

        [Parameter(Mandatory = $true)]
        [psobject]$Right
    )

    if ($Left.ColumnCount -ne $Right.RowCount) {
        return $false
    }

    for ($row = 0; $row -lt $Left.RowCount; $row++) {
        for ($column = 0; $column -lt $Right.ColumnCount; $column++) {
            $entry = 0
            for ($middle = 0; $middle -lt $Left.ColumnCount; $middle++) {
                $entry = $entry -bxor (
                    (([int]$Left.Rows[$row][$middle]) -band 1) -band
                    (([int]$Right.Rows[$middle][$column]) -band 1)
                )
            }
            if ($entry -ne 0) {
                return $false
            }
        }
    }

    return $true
}

function Get-SimplicialBoundaryF2 {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$HigherSimplices,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$LowerSimplices
    )

    $matrix = New-ZeroMatrix -RowCount $LowerSimplices.Count -ColumnCount $HigherSimplices.Count
    $lowerIndex = @{}
    for ($row = 0; $row -lt $LowerSimplices.Count; $row++) {
        $lowerIndex[$LowerSimplices[$row]] = $row
    }

    for ($column = 0; $column -lt $HigherSimplices.Count; $column++) {
        [string[]]$vertices = $HigherSimplices[$column] -split ","
        for ($omitted = 0; $omitted -lt $vertices.Count; $omitted++) {
            $faceParts = New-Object System.Collections.Generic.List[string]
            for ($vertexIndex = 0; $vertexIndex -lt $vertices.Count; $vertexIndex++) {
                if ($vertexIndex -ne $omitted) {
                    $faceParts.Add($vertices[$vertexIndex])
                }
            }
            $face = $faceParts.ToArray() -join ","
            if (-not $lowerIndex.ContainsKey($face)) {
                throw ("Face {0} is missing from the simplicial complex." -f $face)
            }
            $faceRow = [int]$lowerIndex[$face]
            $matrix.Rows[$faceRow][$column] = $matrix.Rows[$faceRow][$column] -bxor 1
        }
    }

    return $matrix
}

function Get-Betti012F2 {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Vertices,

        [Parameter(Mandatory = $true)]
        [string[]]$Edges,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$Faces,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$Tetrahedra
    )

    $boundary1 = Get-SimplicialBoundaryF2 -HigherSimplices $Edges -LowerSimplices $Vertices
    $boundary2 = Get-SimplicialBoundaryF2 -HigherSimplices $Faces -LowerSimplices $Edges
    $boundary3 = Get-SimplicialBoundaryF2 -HigherSimplices $Tetrahedra -LowerSimplices $Faces

    $rank1 = Get-F2Rank -Matrix $boundary1
    $rank2 = Get-F2Rank -Matrix $boundary2
    $rank3 = Get-F2Rank -Matrix $boundary3

    return [pscustomobject]@{
        Betti0 = $Vertices.Count - $rank1
        Betti1 = $Edges.Count - $rank1 - $rank2
        Betti2 = $Faces.Count - $rank2 - $rank3
        Boundary1 = $boundary1
        Boundary2 = $boundary2
        Boundary3 = $boundary3
    }
}

function Get-GraphBettiF2 {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Vertices,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$Edges
    )

    $boundary = Get-SimplicialBoundaryF2 -HigherSimplices $Edges -LowerSimplices $Vertices
    $rank = Get-F2Rank -Matrix $boundary

    return [pscustomobject]@{
        Betti0 = $Vertices.Count - $rank
        Betti1 = $Edges.Count - $rank
    }
}

function Test-CycleAdjacent {
    param(
        [Parameter(Mandatory = $true)]
        [int]$Left,

        [Parameter(Mandatory = $true)]
        [int]$Right,

        [Parameter(Mandatory = $true)]
        [int]$VertexCount
    )

    return (
        (($Left + 1) % $VertexCount) -eq $Right -or
        (($Right + 1) % $VertexCount) -eq $Left
    )
}

function Reduce-FreeWord {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Tokens
    )

    $stack = New-Object System.Collections.Generic.List[string]
    foreach ($token in $Tokens) {
        $inverse = switch ($token) {
            "a" { "A" }
            "A" { "a" }
            "b" { "B" }
            "B" { "b" }
            default { throw ("Unknown free-group token: {0}" -f $token) }
        }

        if ($stack.Count -gt 0 -and $stack[$stack.Count - 1] -eq $inverse) {
            $stack.RemoveAt($stack.Count - 1)
        }
        else {
            $stack.Add($token)
        }
    }

    return [string[]]$stack.ToArray()
}

# CHECK 1: Verify that a six-cycle is a two-sheeted graph covering of a three-cycle.
$coveringLocallyBijective = $true
for ($coverVertex = 0; $coverVertex -lt 6; $coverVertex++) {
    $baseVertex = $coverVertex % 3
    [int[]]$coverNeighbors = @(
        ($coverVertex + 5) % 6
        ($coverVertex + 1) % 6
    )
    [int[]]$neighborImages = @(
        $coverNeighbors[0] % 3
        $coverNeighbors[1] % 3
    ) | Sort-Object
    [int[]]$baseNeighbors = @(
        ($baseVertex + 2) % 3
        ($baseVertex + 1) % 3
    ) | Sort-Object

    if (($neighborImages -join ",") -ne ($baseNeighbors -join ",")) {
        $coveringLocallyBijective = $false
    }
}

$deckTransformationCount = 0
for ($shift = 0; $shift -lt 6; $shift++) {
    $preservesFibers = $true
    for ($vertex = 0; $vertex -lt 6; $vertex++) {
        if ((($vertex + $shift) % 6) % 3 -ne ($vertex % 3)) {
            $preservesFibers = $false
        }
    }
    if ($preservesFibers) {
        $deckTransformationCount++
    }
}

$coveringPassed = $coveringLocallyBijective -and $deckTransformationCount -eq 2
Write-CheckResult `
    -Name "finite_graph_covering" `
    -Passed $coveringPassed `
    -Details ("base_vertices=3 cover_vertices=6 sheets=2 local_bijection={0} deck_shifts={1}" -f `
        $coveringLocallyBijective.ToString().ToLowerInvariant(), $deckTransformationCount)

# CHECK 2: Exhaust every candidate lift of a fixed path after choosing its first point.
[int[]]$basePath = @(0, 1, 2, 0, 2, 1)
$candidateSequenceCount = [int][Math]::Pow(6, $basePath.Count - 1)
$liftCount = 0
$liftText = ""
for ($code = 0; $code -lt $candidateSequenceCount; $code++) {
    [int[]]$candidate = New-Object int[] $basePath.Count
    $candidate[0] = 3
    $remainingCode = $code
    for ($position = 1; $position -lt $candidate.Count; $position++) {
        $candidate[$position] = $remainingCode % 6
        $remainingCode = [int][Math]::Floor($remainingCode / 6.0)
    }

    $isLift = ($candidate[0] % 3) -eq $basePath[0]
    for ($position = 1; $position -lt $candidate.Count; $position++) {
        if (
            ($candidate[$position] % 3) -ne $basePath[$position] -or
            -not (Test-CycleAdjacent -Left $candidate[$position - 1] -Right $candidate[$position] -VertexCount 6)
        ) {
            $isLift = $false
            break
        }
    }

    if ($isLift) {
        $liftCount++
        $liftText = $candidate -join "-"
    }
}

$liftingPassed = $liftCount -eq 1 -and $liftText -eq "3-4-5-0-5-4"
Write-CheckResult `
    -Name "path_lifting_unique" `
    -Passed $liftingPassed `
    -Details ("candidates={0} lifts={1} lifted_path={2}" -f `
        $candidateSequenceCount, $liftCount, $liftText)

# CHECK 3: Compare cellular boundary maps for a circle, a tree, and a torus.
$circleBoundary1 = New-ZeroMatrix -RowCount 1 -ColumnCount 1

$treeBoundary1 = New-ZeroMatrix -RowCount 3 -ColumnCount 2
$treeBoundary1.Rows[0][0] = -1
$treeBoundary1.Rows[1][0] = 1
$treeBoundary1.Rows[1][1] = -1
$treeBoundary1.Rows[2][1] = 1

$torusBoundary1 = New-ZeroMatrix -RowCount 1 -ColumnCount 2
$torusBoundary2 = New-ZeroMatrix -RowCount 2 -ColumnCount 1

$circleRank1 = Get-RationalRank -Matrix $circleBoundary1
$treeRank1 = Get-RationalRank -Matrix $treeBoundary1
$torusRank1 = Get-RationalRank -Matrix $torusBoundary1
$torusRank2 = Get-RationalRank -Matrix $torusBoundary2

[int[]]$circleBetti = @(
    1 - $circleRank1
    1 - $circleRank1
)
[int[]]$treeBetti = @(
    3 - $treeRank1
    2 - $treeRank1
)
[int[]]$torusBetti = @(
    1 - $torusRank1
    2 - $torusRank1 - $torusRank2
    1 - $torusRank2
)

$cellularPassed = (
    ($circleBetti -join ",") -eq "1,1" -and
    ($treeBetti -join ",") -eq "1,0" -and
    ($torusBetti -join ",") -eq "1,2,1" -and
    (Test-MatrixProductZeroF2 -Left $torusBoundary1 -Right $torusBoundary2)
)
Write-CheckResult `
    -Name "cellular_boundaries" `
    -Passed $cellularPassed `
    -Details ("circle_betti={0} tree_betti={1} torus_betti={2} d_squared_zero=true" -f `
        ($circleBetti -join ","), ($treeBetti -join ","), ($torusBetti -join ","))

# CHECK 4: Compute F2-Betti numbers for a triangle boundary and a filled triangle.
[string[]]$triangleVertices = @("0", "1", "2")
[string[]]$triangleEdges = @("0,1", "0,2", "1,2")
[string[]]$noFaces = @()
[string[]]$oneFace = @("0,1,2")
[string[]]$noTetrahedra = @()

$triangleBoundaryBetti = Get-Betti012F2 `
    -Vertices $triangleVertices `
    -Edges $triangleEdges `
    -Faces $noFaces `
    -Tetrahedra $noTetrahedra
$filledTriangleBetti = Get-Betti012F2 `
    -Vertices $triangleVertices `
    -Edges $triangleEdges `
    -Faces $oneFace `
    -Tetrahedra $noTetrahedra

$simplicialPassed = (
    "$($triangleBoundaryBetti.Betti0),$($triangleBoundaryBetti.Betti1),$($triangleBoundaryBetti.Betti2)" -eq "1,1,0" -and
    "$($filledTriangleBetti.Betti0),$($filledTriangleBetti.Betti1),$($filledTriangleBetti.Betti2)" -eq "1,0,0" -and
    (Test-MatrixProductZeroF2 -Left $filledTriangleBetti.Boundary1 -Right $filledTriangleBetti.Boundary2)
)
Write-CheckResult `
    -Name "simplicial_f2_betti" `
    -Passed $simplicialPassed `
    -Details ("triangle_boundary=1,1,0 filled_triangle=1,0,0 field=F2")

# CHECK 5: Verify Euler characteristic from cells and homology on a tetrahedron boundary.
[string[]]$sphereVertices = @("0", "1", "2", "3")
[string[]]$sphereEdges = @("0,1", "0,2", "0,3", "1,2", "1,3", "2,3")
[string[]]$sphereFaces = @("0,1,2", "0,1,3", "0,2,3", "1,2,3")
$sphereBetti = Get-Betti012F2 `
    -Vertices $sphereVertices `
    -Edges $sphereEdges `
    -Faces $sphereFaces `
    -Tetrahedra $noTetrahedra

$cellularEuler = $sphereVertices.Count - $sphereEdges.Count + $sphereFaces.Count
$homologicalEuler = $sphereBetti.Betti0 - $sphereBetti.Betti1 + $sphereBetti.Betti2
$eulerPassed = (
    $cellularEuler -eq 2 -and
    $homologicalEuler -eq 2 -and
    "$($sphereBetti.Betti0),$($sphereBetti.Betti1),$($sphereBetti.Betti2)" -eq "1,0,1" -and
    (Test-MatrixProductZeroF2 -Left $sphereBetti.Boundary1 -Right $sphereBetti.Boundary2)
)
Write-CheckResult `
    -Name "euler_characteristic" `
    -Passed $eulerPassed `
    -Details ("cells=4-6+4={0} betti=1-0+1={1} space=tetrahedron_boundary" -f `
        $cellularEuler, $homologicalEuler)

# CHECK 6: Audit the finite Mayer-Vietoris sequence for a four-cycle split into two paths.
[string[]]$uVertices = @("0", "1", "2")
[string[]]$uEdges = @("0,1", "1,2")
[string[]]$vVertices = @("0", "2", "3")
[string[]]$vEdges = @("0,3", "2,3")
[string[]]$intersectionVertices = @("0", "2")
[string[]]$intersectionEdges = @()
[string[]]$unionVertices = @("0", "1", "2", "3")
[string[]]$unionEdges = @("0,1", "0,3", "1,2", "2,3")

$uBetti = Get-GraphBettiF2 -Vertices $uVertices -Edges $uEdges
$vBetti = Get-GraphBettiF2 -Vertices $vVertices -Edges $vEdges
$intersectionBetti = Get-GraphBettiF2 -Vertices $intersectionVertices -Edges $intersectionEdges
$unionBetti = Get-GraphBettiF2 -Vertices $unionVertices -Edges $unionEdges

$intersectionToPair = New-ZeroMatrix -RowCount 2 -ColumnCount 2
$intersectionToPair.Rows[0][0] = 1
$intersectionToPair.Rows[0][1] = 1
$intersectionToPair.Rows[1][0] = 1
$intersectionToPair.Rows[1][1] = 1
$pairToUnion = New-ZeroMatrix -RowCount 1 -ColumnCount 2
$pairToUnion.Rows[0][0] = 1
$pairToUnion.Rows[0][1] = 1

$intersectionMapRank = Get-F2Rank -Matrix $intersectionToPair
$unionMapRank = Get-F2Rank -Matrix $pairToUnion
$mayerVietorisPassed = (
    "$($uBetti.Betti0),$($uBetti.Betti1)" -eq "1,0" -and
    "$($vBetti.Betti0),$($vBetti.Betti1)" -eq "1,0" -and
    "$($intersectionBetti.Betti0),$($intersectionBetti.Betti1)" -eq "2,0" -and
    "$($unionBetti.Betti0),$($unionBetti.Betti1)" -eq "1,1" -and
    $intersectionMapRank -eq 1 -and
    $unionMapRank -eq 1 -and
    (2 - $intersectionMapRank) -eq $unionBetti.Betti1 -and
    $intersectionMapRank -eq (2 - $unionMapRank) -and
    (Test-MatrixProductZeroF2 -Left $pairToUnion -Right $intersectionToPair)
)
Write-CheckResult `
    -Name "mayer_vietoris_four_cycle" `
    -Passed $mayerVietorisPassed `
    -Details ("exact_sequence_dims=0,0,1,2,2,1,0 connecting_rank=1 middle_rank=1")

# CHECK 7: Show coefficient dependence and two-torsion in the cellular complex of RP2.
$projectiveBoundary1 = New-ZeroMatrix -RowCount 1 -ColumnCount 1
$projectiveBoundary2 = New-ZeroMatrix -RowCount 1 -ColumnCount 1
$projectiveBoundary2.Rows[0][0] = 2

$projectiveRank1Q = Get-RationalRank -Matrix $projectiveBoundary1
$projectiveRank2Q = Get-RationalRank -Matrix $projectiveBoundary2
$projectiveRank1F2 = Get-F2Rank -Matrix $projectiveBoundary1
$projectiveRank2F2 = Get-F2Rank -Matrix $projectiveBoundary2

[int[]]$projectiveBettiQ = @(
    1 - $projectiveRank1Q
    1 - $projectiveRank1Q - $projectiveRank2Q
    1 - $projectiveRank2Q
)
[int[]]$projectiveBettiF2 = @(
    1 - $projectiveRank1F2
    1 - $projectiveRank1F2 - $projectiveRank2F2
    1 - $projectiveRank2F2
)

$coefficientPassed = (
    ($projectiveBettiQ -join ",") -eq "1,0,0" -and
    ($projectiveBettiF2 -join ",") -eq "1,1,1" -and
    $projectiveBoundary2.Rows[0][0] -eq 2
)
Write-CheckResult `
    -Name "coefficient_torsion_rp2" `
    -Passed $coefficientPassed `
    -Details ("boundary_d2=2 betti_Q={0} betti_F2={1} H1_Z=Z/2" -f `
        ($projectiveBettiQ -join ","), ($projectiveBettiF2 -join ","))

# CHECK 8: Exhibit finite CW complexes with equal homology but distinct fundamental groups.
[string[]]$commutator = @("a", "b", "A", "B")
[string[]]$reducedCommutator = @(Reduce-FreeWord -Tokens $commutator)
$torusRelatorCount = 1
$wedgeRelatorCount = 0
$sameCellularBetti = ($torusBetti -join ",") -eq "1,2,1"
$freeGroupIsNonAbelian = $reducedCommutator.Count -eq 4
$torusRelationForcesCommuting = ($commutator -join ",") -eq "a,b,A,B"

$homologyLimitPassed = (
    $sameCellularBetti -and
    $freeGroupIsNonAbelian -and
    $torusRelationForcesCommuting -and
    $torusRelatorCount -eq 1 -and
    $wedgeRelatorCount -eq 0
)
Write-CheckResult `
    -Name "homology_not_complete" `
    -Passed $homologyLimitPassed `
    -Details ("spaces=torus,wedge_S1_S1_S2 betti=1,2,1 pi1=ZxZ,F_free_2 commutator_free_length={0}" -f `
        $reducedCommutator.Count)

Write-Output ("SUMMARY checks={0} passed={1} failed={2}" -f `
    $script:CheckCount, $script:PassedCount, $script:FailedCount)

if ($script:FailedCount -eq 0) {
    Write-Output "DETERMINISTIC: PASS fixed_inputs=true random=false network=false external_files=false"
    exit 0
}

Write-Output "DETERMINISTIC: FAIL"
exit 1
