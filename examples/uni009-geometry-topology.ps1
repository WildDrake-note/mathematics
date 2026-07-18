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

function Assert-SequenceEqual {
    param(
        [object[]]$Actual,
        [object[]]$Expected,
        [string]$Label
    )

    Assert-Equal -Actual $Actual.Count -Expected $Expected.Count -Label ($Label + ' length')
    for ($i = 0; $i -lt $Actual.Count; $i++) {
        Assert-Equal `
            -Actual $Actual[$i] `
            -Expected $Expected[$i] `
            -Label ('{0}[{1}]' -f $Label, $i)
    }
}

function New-F2Matrix {
    param(
        [int]$Rows,
        [int]$Columns,
        [string[]]$OneCoordinates
    )

    if ($Rows -lt 1 -or $Columns -lt 1) {
        throw 'An F2 matrix in this example must have positive dimensions.'
    }

    $matrix = [int[,]]::new($Rows, $Columns)
    foreach ($coordinate in $OneCoordinates) {
        $parts = $coordinate.Split(',')
        if ($parts.Count -ne 2) {
            throw ('Invalid matrix coordinate: {0}' -f $coordinate)
        }

        $row = [int]$parts[0]
        $column = [int]$parts[1]
        if (
            $row -lt 0 -or
            $row -ge $Rows -or
            $column -lt 0 -or
            $column -ge $Columns
        ) {
            throw ('Matrix coordinate is outside the matrix: {0}' -f $coordinate)
        }

        if ($matrix[$row, $column] -ne 0) {
            throw ('Duplicate matrix coordinate: {0}' -f $coordinate)
        }
        $matrix[$row, $column] = 1
    }

    return ,$matrix
}

function Get-F2Rank {
    param([int[,]]$Matrix)

    $working = [int[,]]$Matrix.Clone()
    $rowCount = $working.GetLength(0)
    $columnCount = $working.GetLength(1)
    $rank = 0

    for (
        $column = 0;
        $column -lt $columnCount -and $rank -lt $rowCount;
        $column++
    ) {
        $pivotRow = -1
        for ($row = $rank; $row -lt $rowCount; $row++) {
            $working[$row, $column] = $working[$row, $column] -band 1
            if ($working[$row, $column] -eq 1) {
                $pivotRow = $row
                break
            }
        }

        if ($pivotRow -lt 0) {
            continue
        }

        if ($pivotRow -ne $rank) {
            for ($j = 0; $j -lt $columnCount; $j++) {
                $temporary = $working[$rank, $j]
                $working[$rank, $j] = $working[$pivotRow, $j]
                $working[$pivotRow, $j] = $temporary
            }
        }

        for ($row = 0; $row -lt $rowCount; $row++) {
            if (
                $row -ne $rank -and
                (($working[$row, $column] -band 1) -eq 1)
            ) {
                for ($j = $column; $j -lt $columnCount; $j++) {
                    $working[$row, $j] =
                        $working[$row, $j] -bxor $working[$rank, $j]
                }
            }
        }

        $rank++
    }

    return $rank
}

function Assert-F2ProductIsZero {
    param(
        [int[,]]$Left,
        [int[,]]$Right,
        [string]$Label
    )

    if ($Left.GetLength(1) -ne $Right.GetLength(0)) {
        throw ('{0}: incompatible matrix dimensions' -f $Label)
    }

    for ($row = 0; $row -lt $Left.GetLength(0); $row++) {
        for ($column = 0; $column -lt $Right.GetLength(1); $column++) {
            $entry = 0
            for ($middle = 0; $middle -lt $Left.GetLength(1); $middle++) {
                $entry = $entry -bxor (
                    ($Left[$row, $middle] -band 1) *
                    ($Right[$middle, $column] -band 1)
                )
            }
            Assert-Equal `
                -Actual $entry `
                -Expected 0 `
                -Label ('{0}[{1},{2}]' -f $Label, $row, $column)
        }
    }
}

function Get-ComplexSummary {
    param(
        [string]$Name,
        [int[]]$SimplexCounts,
        [object[]]$Boundaries,
        [int[]]$ExpectedRanks,
        [int[]]$ExpectedBetti,
        [int]$ExpectedEuler
    )

    if ($SimplexCounts.Count -lt 2) {
        throw ('{0}: at least dimensions zero and one are required' -f $Name)
    }

    $rankByBoundaryDimension = [int[]]::new($SimplexCounts.Count + 1)
    foreach ($boundary in $Boundaries) {
        $dimension = [int]$boundary.Dimension
        $matrix = [int[,]]$boundary.Matrix
        if ($dimension -lt 1 -or $dimension -ge $SimplexCounts.Count) {
            throw ('{0}: invalid boundary dimension {1}' -f $Name, $dimension)
        }

        Assert-Equal `
            -Actual $matrix.GetLength(0) `
            -Expected $SimplexCounts[$dimension - 1] `
            -Label ('{0} boundary {1} row count' -f $Name, $dimension)
        Assert-Equal `
            -Actual $matrix.GetLength(1) `
            -Expected $SimplexCounts[$dimension] `
            -Label ('{0} boundary {1} column count' -f $Name, $dimension)

        $rankByBoundaryDimension[$dimension] = Get-F2Rank -Matrix $matrix
    }

    for ($dimension = 2; $dimension -lt $SimplexCounts.Count; $dimension++) {
        $lowerWrapper = $Boundaries |
            Where-Object { [int]$_.Dimension -eq ($dimension - 1) } |
            Select-Object -First 1
        $upperWrapper = $Boundaries |
            Where-Object { [int]$_.Dimension -eq $dimension } |
            Select-Object -First 1
        if ($null -eq $lowerWrapper -or $null -eq $upperWrapper) {
            throw ('{0}: a boundary matrix is missing' -f $Name)
        }
        Assert-F2ProductIsZero `
            -Left ([int[,]]$lowerWrapper.Matrix) `
            -Right ([int[,]]$upperWrapper.Matrix) `
            -Label ('{0} boundary squared at dimension {1}' -f $Name, $dimension)
    }

    $betti = [int[]]::new($SimplexCounts.Count)
    $simplexEuler = 0
    $homologyEuler = 0
    for ($dimension = 0; $dimension -lt $SimplexCounts.Count; $dimension++) {
        $betti[$dimension] =
            $SimplexCounts[$dimension] -
            $rankByBoundaryDimension[$dimension] -
            $rankByBoundaryDimension[$dimension + 1]
        Assert-True `
            -Condition ($betti[$dimension] -ge 0) `
            -Label ('{0} nonnegative Betti number {1}' -f $Name, $dimension)

        if (($dimension % 2) -eq 0) {
            $simplexEuler += $SimplexCounts[$dimension]
            $homologyEuler += $betti[$dimension]
        }
        else {
            $simplexEuler -= $SimplexCounts[$dimension]
            $homologyEuler -= $betti[$dimension]
        }
    }

    $actualRanks = @(
        for ($dimension = 1; $dimension -lt $SimplexCounts.Count; $dimension++) {
            $rankByBoundaryDimension[$dimension]
        }
    )
    Assert-SequenceEqual `
        -Actual ([object[]]$actualRanks) `
        -Expected ([object[]]$ExpectedRanks) `
        -Label ($Name + ' boundary ranks')
    Assert-SequenceEqual `
        -Actual ([object[]]$betti) `
        -Expected ([object[]]$ExpectedBetti) `
        -Label ($Name + ' Betti numbers')
    Assert-Equal `
        -Actual $simplexEuler `
        -Expected $ExpectedEuler `
        -Label ($Name + ' simplex Euler characteristic')
    Assert-Equal `
        -Actual $homologyEuler `
        -Expected $ExpectedEuler `
        -Label ($Name + ' homology Euler characteristic')

    return [pscustomobject]@{
        Name = $Name
        SimplexCounts = $SimplexCounts
        BoundaryRanks = [int[]]$actualRanks
        Betti = $betti
        Euler = $simplexEuler
    }
}

function Get-IntegerRank {
    param([long[,]]$Matrix)

    $rowCount = $Matrix.GetLength(0)
    $columnCount = $Matrix.GetLength(1)
    $working = [System.Numerics.BigInteger[,]]::new($rowCount, $columnCount)
    for ($row = 0; $row -lt $rowCount; $row++) {
        for ($column = 0; $column -lt $columnCount; $column++) {
            $working[$row, $column] =
                [System.Numerics.BigInteger]$Matrix[$row, $column]
        }
    }

    $rank = 0
    for (
        $column = 0;
        $column -lt $columnCount -and $rank -lt $rowCount;
        $column++
    ) {
        $pivotRow = -1
        for ($row = $rank; $row -lt $rowCount; $row++) {
            if ($working[$row, $column] -ne 0) {
                $pivotRow = $row
                break
            }
        }
        if ($pivotRow -lt 0) {
            continue
        }

        if ($pivotRow -ne $rank) {
            for ($j = 0; $j -lt $columnCount; $j++) {
                $temporary = $working[$rank, $j]
                $working[$rank, $j] = $working[$pivotRow, $j]
                $working[$pivotRow, $j] = $temporary
            }
        }

        $pivot = $working[$rank, $column]
        for ($row = $rank + 1; $row -lt $rowCount; $row++) {
            $factor = $working[$row, $column]
            if ($factor -eq 0) {
                continue
            }
            for ($j = $column + 1; $j -lt $columnCount; $j++) {
                $working[$row, $j] =
                    $pivot * $working[$row, $j] -
                    $factor * $working[$rank, $j]
            }
            $working[$row, $column] = 0
        }
        $rank++
    }

    return $rank
}

function Get-NormalizedMod {
    param(
        [int]$Value,
        [int]$Prime
    )

    return (($Value % $Prime) + $Prime) % $Prime
}

function Get-ModularInverse {
    param(
        [int]$Value,
        [int]$Prime
    )

    $normalized = Get-NormalizedMod -Value $Value -Prime $Prime
    for ($candidate = 1; $candidate -lt $Prime; $candidate++) {
        if ((($normalized * $candidate) % $Prime) -eq 1) {
            return $candidate
        }
    }
    throw ('{0} has no inverse modulo {1}' -f $Value, $Prime)
}

function Get-ProjectiveKey {
    param(
        [int[]]$Coordinates,
        [int]$Prime
    )

    $firstNonzero = -1
    for ($i = 0; $i -lt $Coordinates.Count; $i++) {
        if ((Get-NormalizedMod -Value $Coordinates[$i] -Prime $Prime) -ne 0) {
            $firstNonzero = $i
            break
        }
    }
    if ($firstNonzero -lt 0) {
        throw 'The zero vector does not define a projective point.'
    }

    $inverse = Get-ModularInverse `
        -Value $Coordinates[$firstNonzero] `
        -Prime $Prime
    $normalized = @(
        foreach ($coordinate in $Coordinates) {
            Get-NormalizedMod `
                -Value ($coordinate * $inverse) `
                -Prime $Prime
        }
    )
    return ($normalized -join ',')
}

$triangleBoundaryD1 = New-F2Matrix `
    -Rows 3 `
    -Columns 3 `
    -OneCoordinates @(
        '0,0', '1,0',
        '0,1', '2,1',
        '1,2', '2,2'
    )

$filledTriangleD2 = New-F2Matrix `
    -Rows 3 `
    -Columns 1 `
    -OneCoordinates @('0,0', '1,0', '2,0')

$tetrahedronBoundaryD1 = New-F2Matrix `
    -Rows 4 `
    -Columns 6 `
    -OneCoordinates @(
        '0,0', '1,0',
        '0,1', '2,1',
        '0,2', '3,2',
        '1,3', '2,3',
        '1,4', '3,4',
        '2,5', '3,5'
    )

$tetrahedronBoundaryD2 = New-F2Matrix `
    -Rows 6 `
    -Columns 4 `
    -OneCoordinates @(
        '0,0', '1,0', '3,0',
        '0,1', '2,1', '4,1',
        '1,2', '2,2', '5,2',
        '3,3', '4,3', '5,3'
    )

$triangleBoundary = Get-ComplexSummary `
    -Name 'triangle-boundary' `
    -SimplexCounts ([int[]](3, 3)) `
    -Boundaries @(
        [pscustomobject]@{
            Dimension = 1
            Matrix = $triangleBoundaryD1
        }
    ) `
    -ExpectedRanks ([int[]](2)) `
    -ExpectedBetti ([int[]](1, 1)) `
    -ExpectedEuler 0

$filledTriangle = Get-ComplexSummary `
    -Name 'filled-triangle' `
    -SimplexCounts ([int[]](3, 3, 1)) `
    -Boundaries @(
        [pscustomobject]@{
            Dimension = 1
            Matrix = $triangleBoundaryD1
        }
        [pscustomobject]@{
            Dimension = 2
            Matrix = $filledTriangleD2
        }
    ) `
    -ExpectedRanks ([int[]](2, 1)) `
    -ExpectedBetti ([int[]](1, 0, 0)) `
    -ExpectedEuler 1

$tetrahedronBoundary = Get-ComplexSummary `
    -Name 'tetrahedron-boundary' `
    -SimplexCounts ([int[]](4, 6, 4)) `
    -Boundaries @(
        [pscustomobject]@{
            Dimension = 1
            Matrix = $tetrahedronBoundaryD1
        }
        [pscustomobject]@{
            Dimension = 2
            Matrix = $tetrahedronBoundaryD2
        }
    ) `
    -ExpectedRanks ([int[]](3, 3)) `
    -ExpectedBetti ([int[]](1, 0, 1)) `
    -ExpectedEuler 2

$spherePoint = [long[]](1, 0, 0)
$sphereValue =
    $spherePoint[0] * $spherePoint[0] +
    $spherePoint[1] * $spherePoint[1] +
    $spherePoint[2] * $spherePoint[2] -
    1
Assert-Equal -Actual $sphereValue -Expected 0 -Label 'sphere point equation'

$sphereJacobian = [long[,]]::new(1, 3)
for ($column = 0; $column -lt 3; $column++) {
    $sphereJacobian[0, $column] = 2 * $spherePoint[$column]
}
$sphereRank = Get-IntegerRank -Matrix $sphereJacobian
$sphereTangentDimension = 3 - $sphereRank
Assert-SequenceEqual `
    -Actual ([object[]]@(
        $sphereJacobian[0, 0],
        $sphereJacobian[0, 1],
        $sphereJacobian[0, 2]
    )) `
    -Expected ([object[]]@(2, 0, 0)) `
    -Label 'sphere Jacobian'
Assert-Equal -Actual $sphereRank -Expected 1 -Label 'sphere Jacobian rank'
Assert-Equal `
    -Actual $sphereTangentDimension `
    -Expected 2 `
    -Label 'sphere tangent dimension'

$sphereTangentBasis = @(
    [pscustomobject]@{
        Coordinates = [long[]](0, 1, 0)
    }
    [pscustomobject]@{
        Coordinates = [long[]](0, 0, 1)
    }
)
foreach ($basisVector in $sphereTangentBasis) {
    $vector = [long[]]$basisVector.Coordinates
    $product = [long]0
    for ($column = 0; $column -lt 3; $column++) {
        $product += $sphereJacobian[0, $column] * $vector[$column]
    }
    Assert-Equal -Actual $product -Expected 0 -Label 'sphere tangent vector'
}

$prime = 5
$projectivePlaneKeys = [System.Collections.Generic.HashSet[string]]::new()
for ($x = 0; $x -lt $prime; $x++) {
    for ($y = 0; $y -lt $prime; $y++) {
        for ($z = 0; $z -lt $prime; $z++) {
            if ($x -eq 0 -and $y -eq 0 -and $z -eq 0) {
                continue
            }
            [void]$projectivePlaneKeys.Add(
                (Get-ProjectiveKey `
                    -Coordinates ([int[]]($x, $y, $z)) `
                    -Prime $prime)
            )
        }
    }
}
Assert-Equal `
    -Actual $projectivePlaneKeys.Count `
    -Expected 31 `
    -Label 'P2(F5) point count'

$conicKeys = @(
    foreach ($key in $projectivePlaneKeys) {
        $coordinates = [int[]]@(
            $key.Split(',') | ForEach-Object { [int]$_ }
        )
        $value = Get-NormalizedMod `
            -Value (
                $coordinates[0] * $coordinates[0] +
                $coordinates[1] * $coordinates[1] -
                $coordinates[2] * $coordinates[2]
            ) `
            -Prime $prime
        if ($value -eq 0) {
            $key

            $gradient = [int[]](
                (Get-NormalizedMod -Value (2 * $coordinates[0]) -Prime $prime),
                (Get-NormalizedMod -Value (2 * $coordinates[1]) -Prime $prime),
                (Get-NormalizedMod -Value (-2 * $coordinates[2]) -Prime $prime)
            )
            Assert-True `
                -Condition (
                    $gradient[0] -ne 0 -or
                    $gradient[1] -ne 0 -or
                    $gradient[2] -ne 0
                ) `
                -Label ('smooth conic point ' + $key)
        }
    }
)
$conicKeys = @(
    $conicKeys |
        Sort-Object {
            $coordinates = $_.Split(',')
            25 * [int]$coordinates[0] +
            5 * [int]$coordinates[1] +
            [int]$coordinates[2]
        }
)
$expectedConicKeys = [string[]](
    '0,1,1',
    '0,1,4',
    '1,0,1',
    '1,0,4',
    '1,2,0',
    '1,3,0'
)
Assert-SequenceEqual `
    -Actual ([object[]]$conicKeys) `
    -Expected ([object[]]$expectedConicKeys) `
    -Label 'F5 conic points'

$projectiveLineKeys = [System.Collections.Generic.HashSet[string]]::new()
$parametrizedConicKeys = [System.Collections.Generic.HashSet[string]]::new()
for ($s = 0; $s -lt $prime; $s++) {
    for ($t = 0; $t -lt $prime; $t++) {
        if ($s -eq 0 -and $t -eq 0) {
            continue
        }
        [void]$projectiveLineKeys.Add(
            (Get-ProjectiveKey `
                -Coordinates ([int[]]($s, $t)) `
                -Prime $prime)
        )
        [void]$parametrizedConicKeys.Add(
            (Get-ProjectiveKey `
                -Coordinates ([int[]]@(
                    ($s * $s - $t * $t),
                    (2 * $s * $t),
                    ($s * $s + $t * $t)
                )) `
                -Prime $prime)
        )
    }
}
Assert-Equal `
    -Actual $projectiveLineKeys.Count `
    -Expected 6 `
    -Label 'P1(F5) point count'
Assert-Equal `
    -Actual $parametrizedConicKeys.Count `
    -Expected 6 `
    -Label 'parametrized conic point count'
foreach ($key in $conicKeys) {
    Assert-True `
        -Condition $parametrizedConicKeys.Contains($key) `
        -Label ('conic parametrization contains ' + $key)
}

foreach ($summary in @(
    $triangleBoundary,
    $filledTriangle,
    $tetrahedronBoundary
)) {
    Write-Output (
        'F2 homology: {0} f={1} ranks={2} betti={3} chi={4}' -f
        $summary.Name,
        ($summary.SimplexCounts -join ','),
        ($summary.BoundaryRanks -join ','),
        ($summary.Betti -join ','),
        $summary.Euler
    )
}
Write-Output (
    'sphere Jacobian: point=({0}) gradient=({1}) rank={2} tangent_dim={3}' -f
    ($spherePoint -join ','),
    (@(
        $sphereJacobian[0, 0],
        $sphereJacobian[0, 1],
        $sphereJacobian[0, 2]
    ) -join ','),
    $sphereRank,
    $sphereTangentDimension
)
Write-Output (
    'F5 projective conic X^2+Y^2-Z^2=0: ambient_points={0} curve_points={1} points={2}' -f
    $projectivePlaneKeys.Count,
    $conicKeys.Count,
    ($conicKeys -join ';')
)
Write-Output 'all assertions passed'
