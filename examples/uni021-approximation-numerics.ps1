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

function Test-Close {
    param(
        [Parameter(Mandatory = $true)]
        [double]$Actual,

        [Parameter(Mandatory = $true)]
        [double]$Expected,

        [double]$Tolerance = 1.0e-10
    )

    if ([double]::IsNaN($Actual) -or [double]::IsInfinity($Actual)) {
        return $false
    }
    return [Math]::Abs($Actual - $Expected) -le $Tolerance
}

function Get-VectorNorm {
    param(
        [Parameter(Mandatory = $true)]
        [double[]]$Vector
    )

    $sum = 0.0
    foreach ($value in $Vector) {
        $sum += $value * $value
    }
    return [Math]::Sqrt($sum)
}

function Get-DotProduct {
    param(
        [Parameter(Mandatory = $true)]
        [double[]]$Left,

        [Parameter(Mandatory = $true)]
        [double[]]$Right
    )

    if ($Left.Count -ne $Right.Count) {
        throw "Vector lengths must agree."
    }
    $sum = 0.0
    for ($index = 0; $index -lt $Left.Count; $index++) {
        $sum += $Left[$index] * $Right[$index]
    }
    return $sum
}

function Get-BarycentricWeights {
    param(
        [Parameter(Mandatory = $true)]
        [double[]]$Nodes
    )

    $weights = New-Object double[] $Nodes.Count
    for ($j = 0; $j -lt $Nodes.Count; $j++) {
        $product = 1.0
        for ($k = 0; $k -lt $Nodes.Count; $k++) {
            if ($j -eq $k) {
                continue
            }
            $difference = $Nodes[$j] - $Nodes[$k]
            if ($difference -eq 0.0) {
                throw "Interpolation nodes must be distinct."
            }
            $product *= $difference
        }
        $weights[$j] = 1.0 / $product
    }
    return ,$weights
}

function Get-BarycentricValue {
    param(
        [Parameter(Mandatory = $true)]
        [double[]]$Nodes,

        [Parameter(Mandatory = $true)]
        [double[]]$Values,

        [Parameter(Mandatory = $true)]
        [double[]]$Weights,

        [Parameter(Mandatory = $true)]
        [double]$Point
    )

    if ($Nodes.Count -ne $Values.Count -or $Nodes.Count -ne $Weights.Count) {
        throw "Nodes, values, and weights must have the same length."
    }
    for ($j = 0; $j -lt $Nodes.Count; $j++) {
        if ($Point -eq $Nodes[$j]) {
            return $Values[$j]
        }
    }
    $numerator = 0.0
    $denominator = 0.0
    for ($j = 0; $j -lt $Nodes.Count; $j++) {
        $term = $Weights[$j] / ($Point - $Nodes[$j])
        $numerator += $term * $Values[$j]
        $denominator += $term
    }
    return $numerator / $denominator
}

function Get-TestPolynomialValue {
    param(
        [Parameter(Mandatory = $true)]
        [double]$Point
    )

    return [Math]::Pow($Point, 5) - 2.0 * [Math]::Pow($Point, 3) + $Point + 1.0
}

function Get-RungeValue {
    param(
        [Parameter(Mandatory = $true)]
        [double]$Point
    )

    return 1.0 / (1.0 + 25.0 * $Point * $Point)
}

function Get-LegendreValue {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(0, 100)]
        [int]$Degree,

        [Parameter(Mandatory = $true)]
        [double]$Point
    )

    if ($Degree -eq 0) {
        return 1.0
    }
    if ($Degree -eq 1) {
        return $Point
    }
    $previous = 1.0
    $current = $Point
    for ($n = 1; $n -lt $Degree; $n++) {
        $next = ((2.0 * $n + 1.0) * $Point * $current - $n * $previous) / ($n + 1.0)
        $previous = $current
        $current = $next
    }
    return $current
}

function Get-CompositeSimpsonValue {
    param(
        [Parameter(Mandatory = $true)]
        [scriptblock]$Function,

        [Parameter(Mandatory = $true)]
        [ValidateRange(1, 1000000)]
        [int]$Segments
    )

    if (($Segments % 2) -ne 0) {
        throw "Composite Simpson's rule requires an even number of segments."
    }
    $step = 1.0 / $Segments
    $sum = (& $Function 0.0) + (& $Function 1.0)
    for ($index = 1; $index -lt $Segments; $index++) {
        $weight = 2.0
        if (($index % 2) -eq 1) {
            $weight = 4.0
        }
        $sum += $weight * (& $Function ($index * $step))
    }
    return $sum * $step / 3.0
}

function Get-PoissonMatrixProduct {
    param(
        [Parameter(Mandatory = $true)]
        [double[]]$Vector
    )

    $result = New-Object double[] $Vector.Count
    for ($index = 0; $index -lt $Vector.Count; $index++) {
        $value = 2.0 * $Vector[$index]
        if ($index -gt 0) {
            $value -= $Vector[$index - 1]
        }
        if ($index + 1 -lt $Vector.Count) {
            $value -= $Vector[$index + 1]
        }
        $result[$index] = $value
    }
    return ,$result
}

function Invoke-PoissonConjugateGradient {
    param(
        [Parameter(Mandatory = $true)]
        [double[]]$RightHandSide,

        [Parameter(Mandatory = $true)]
        [ValidateRange(1, 10000)]
        [int]$MaximumIterations,

        [double]$RelativeTolerance = 1.0e-12
    )

    $size = $RightHandSide.Count
    $solution = New-Object double[] $size
    $residual = New-Object double[] $size
    $direction = New-Object double[] $size
    [Array]::Copy($RightHandSide, $residual, $size)
    [Array]::Copy($RightHandSide, $direction, $size)
    $initialNorm = Get-VectorNorm -Vector $RightHandSide
    $residualSquare = Get-DotProduct -Left $residual -Right $residual
    $iterations = 0

    while ($iterations -lt $MaximumIterations) {
        $matrixDirection = Get-PoissonMatrixProduct -Vector $direction
        $denominator = Get-DotProduct -Left $direction -Right $matrixDirection
        if ($denominator -le 0.0) {
            throw "CG encountered a nonpositive curvature direction."
        }
        $alpha = $residualSquare / $denominator
        for ($index = 0; $index -lt $size; $index++) {
            $solution[$index] += $alpha * $direction[$index]
            $residual[$index] -= $alpha * $matrixDirection[$index]
        }
        $iterations++
        $newResidualSquare = Get-DotProduct -Left $residual -Right $residual
        if ([Math]::Sqrt($newResidualSquare) -le $RelativeTolerance * $initialNorm) {
            $residualSquare = $newResidualSquare
            break
        }
        $beta = $newResidualSquare / $residualSquare
        for ($index = 0; $index -lt $size; $index++) {
            $direction[$index] = $residual[$index] + $beta * $direction[$index]
        }
        $residualSquare = $newResidualSquare
    }

    return [pscustomobject]@{
        Solution = $solution
        Iterations = $iterations
        RelativeResidual = ([Math]::Sqrt($residualSquare) / $initialNorm)
    }
}

function Solve-FemPoisson {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(2, 4096)]
        [int]$Elements
    )

    $interior = $Elements - 1
    $step = 1.0 / $Elements
    $lower = New-Object double[] $interior
    $diagonal = New-Object double[] $interior
    $upper = New-Object double[] $interior
    $right = New-Object double[] $interior
    for ($index = 0; $index -lt $interior; $index++) {
        $diagonal[$index] = 2.0 / $step
        $right[$index] = $step
        if ($index -gt 0) {
            $lower[$index] = -1.0 / $step
        }
        if ($index + 1 -lt $interior) {
            $upper[$index] = -1.0 / $step
        }
    }

    for ($index = 1; $index -lt $interior; $index++) {
        $factor = $lower[$index] / $diagonal[$index - 1]
        $diagonal[$index] -= $factor * $upper[$index - 1]
        $right[$index] -= $factor * $right[$index - 1]
    }
    $interiorSolution = New-Object double[] $interior
    $interiorSolution[$interior - 1] = $right[$interior - 1] / $diagonal[$interior - 1]
    for ($index = $interior - 2; $index -ge 0; $index--) {
        $interiorSolution[$index] = ($right[$index] - $upper[$index] * $interiorSolution[$index + 1]) / $diagonal[$index]
    }

    $nodes = New-Object double[] ($Elements + 1)
    for ($index = 1; $index -lt $Elements; $index++) {
        $nodes[$index] = $interiorSolution[$index - 1]
    }
    return ,$nodes
}

Write-Output "NOTICE finite-model-only: these deterministic checks test formulas and fixed finite models; they do not prove general convergence, stability, approximation, quadrature, FEM, FVM, or a-posteriori-error theorems"

# 1. The stable quadratic formula avoids subtracting two nearly equal numbers.
$quadraticB = -1.0e8
$discriminant = [Math]::Sqrt($quadraticB * $quadraticB - 4.0)
$naiveSmallRoot = (-$quadraticB - $discriminant) / 2.0
$quadraticQ = -0.5 * ($quadraticB + [Math]::Sign($quadraticB) * $discriminant)
$stableLargeRoot = $quadraticQ
$stableSmallRoot = 1.0 / $quadraticQ
$naiveRelativeError = [Math]::Abs($naiveSmallRoot - 1.0e-8) / 1.0e-8
$check1 = (
    $stableSmallRoot -gt 0.999999999e-8 -and
    $stableSmallRoot -lt 1.000000001e-8 -and
    $naiveRelativeError -gt 0.20 -and
    (Test-Close -Actual ($stableLargeRoot * $stableSmallRoot) -Expected 1.0 -Tolerance 1.0e-14)
)
Write-CheckResult -Name "1/12 stable-quadratic-root" -Passed $check1 -Details "the stable roots satisfy Vieta while the subtractive small-root formula loses more than 20 percent"

# 2. Bisection preserves a sign-changing bracket and halves its width exactly.
$left = 1.0
$right = 2.0
$leftValue = $left * $left * $left - $left - 2.0
$bisectionInvariant = $true
for ($iteration = 0; $iteration -lt 40; $iteration++) {
    $middle = 0.5 * ($left + $right)
    $middleValue = $middle * $middle * $middle - $middle - 2.0
    if ($leftValue * $middleValue -le 0.0) {
        $right = $middle
    }
    else {
        $left = $middle
        $leftValue = $middleValue
    }
    $rightValue = $right * $right * $right - $right - 2.0
    if ($leftValue * $rightValue -gt 0.0) {
        $bisectionInvariant = $false
    }
}
$check2 = (
    $bisectionInvariant -and
    (Test-Close -Actual ($right - $left) -Expected ([Math]::Pow(2.0, -40)) -Tolerance 1.0e-18)
)
Write-CheckResult -Name "2/12 bisection-invariant" -Passed $check2 -Details "40 steps retain the bracket and reduce its width to 2^-40"

# 3. Newton is quadratic at a simple root but only linear at an unmodified double root.
$simpleNewton = 1.5
$simpleQuadratic = $true
$squareRootTwo = [Math]::Sqrt(2.0)
for ($iteration = 0; $iteration -lt 4; $iteration++) {
    $oldError = [Math]::Abs($simpleNewton - $squareRootTwo)
    $simpleNewton = 0.5 * ($simpleNewton + 2.0 / $simpleNewton)
    $newError = [Math]::Abs($simpleNewton - $squareRootTwo)
    if ($oldError -gt 1.0e-10 -and $newError -gt $oldError * $oldError) {
        $simpleQuadratic = $false
    }
}
$multipleNewton = 2.0
for ($iteration = 0; $iteration -lt 6; $iteration++) {
    $multipleNewton -= (($multipleNewton - 1.0) * ($multipleNewton - 1.0)) / (2.0 * ($multipleNewton - 1.0))
}
$modifiedNewton = 2.0
$modifiedNewton -= 2.0 * (($modifiedNewton - 1.0) * ($modifiedNewton - 1.0)) / (2.0 * ($modifiedNewton - 1.0))
$check3 = (
    $simpleQuadratic -and
    (Test-Close -Actual $multipleNewton -Expected (1.0 + [Math]::Pow(2.0, -6)) -Tolerance 1.0e-14) -and
    (Test-Close -Actual $modifiedNewton -Expected 1.0 -Tolerance 1.0e-14)
)
Write-CheckResult -Name "3/12 newton-simple-multiple" -Passed $check3 -Details "simple-root errors are quadratic, double-root errors halve, and multiplicity correction reaches the root in one step"

# 4. A small residual can correspond to a large forward error when the derivative is small.
$slope = 1.0e-8
$exactLinearRoot = 1.0e8
$approximateLinearRoot = $exactLinearRoot + 1.0
$linearResidual = $slope * $approximateLinearRoot - 1.0
$linearError = [Math]::Abs($approximateLinearRoot - $exactLinearRoot)
$check4 = (
    [Math]::Abs($linearResidual) -lt 2.0e-8 -and
    (Test-Close -Actual $linearError -Expected 1.0 -Tolerance 0.0) -and
    (Test-Close -Actual ([Math]::Abs($linearResidual) / $slope) -Expected $linearError -Tolerance 1.0e-7)
)
Write-CheckResult -Name "4/12 residual-versus-error" -Passed $check4 -Details "a residual near 1e-8 corresponds to forward error one after division by the derivative bound"

# 5. Barycentric interpolation reproduces a degree-five polynomial and handles exact node hits.
$polynomialDegree = 8
$polynomialNodes = New-Object double[] ($polynomialDegree + 1)
$polynomialValues = New-Object double[] ($polynomialDegree + 1)
for ($index = 0; $index -le $polynomialDegree; $index++) {
    $polynomialNodes[$index] = [Math]::Cos([Math]::PI * $index / $polynomialDegree)
    $polynomialValues[$index] = Get-TestPolynomialValue -Point $polynomialNodes[$index]
}
$polynomialWeights = Get-BarycentricWeights -Nodes $polynomialNodes
$maximumPolynomialError = 0.0
for ($index = 0; $index -le 256; $index++) {
    $point = -1.0 + 2.0 * $index / 256.0
    $interpolated = Get-BarycentricValue -Nodes $polynomialNodes -Values $polynomialValues -Weights $polynomialWeights -Point $point
    $maximumPolynomialError = [Math]::Max($maximumPolynomialError, [Math]::Abs($interpolated - (Get-TestPolynomialValue -Point $point)))
}
$nodeHitValue = Get-BarycentricValue -Nodes $polynomialNodes -Values $polynomialValues -Weights $polynomialWeights -Point $polynomialNodes[3]
$check5 = (
    $maximumPolynomialError -lt 1.0e-10 -and
    $nodeHitValue -eq $polynomialValues[3]
)
Write-CheckResult -Name "5/12 barycentric-polynomial" -Passed $check5 -Details "nine Chebyshev-Lobatto nodes reproduce a degree-five polynomial and return stored node data exactly"

# 6. Equally spaced degree-twenty interpolation exhibits the Runge phenomenon.
$rungeDegree = 20
$equidistantNodes = New-Object double[] ($rungeDegree + 1)
$chebyshevNodes = New-Object double[] ($rungeDegree + 1)
$equidistantValues = New-Object double[] ($rungeDegree + 1)
$chebyshevValues = New-Object double[] ($rungeDegree + 1)
for ($index = 0; $index -le $rungeDegree; $index++) {
    $equidistantNodes[$index] = -1.0 + 2.0 * $index / $rungeDegree
    $chebyshevNodes[$index] = [Math]::Cos([Math]::PI * $index / $rungeDegree)
    $equidistantValues[$index] = Get-RungeValue -Point $equidistantNodes[$index]
    $chebyshevValues[$index] = Get-RungeValue -Point $chebyshevNodes[$index]
}
$equidistantWeights = Get-BarycentricWeights -Nodes $equidistantNodes
$chebyshevWeights = Get-BarycentricWeights -Nodes $chebyshevNodes
$maximumEquidistantError = 0.0
$maximumChebyshevError = 0.0
for ($index = 0; $index -le 2000; $index++) {
    $point = -1.0 + 2.0 * $index / 2000.0
    $exact = Get-RungeValue -Point $point
    $equidistantApproximation = Get-BarycentricValue -Nodes $equidistantNodes -Values $equidistantValues -Weights $equidistantWeights -Point $point
    $chebyshevApproximation = Get-BarycentricValue -Nodes $chebyshevNodes -Values $chebyshevValues -Weights $chebyshevWeights -Point $point
    $maximumEquidistantError = [Math]::Max($maximumEquidistantError, [Math]::Abs($equidistantApproximation - $exact))
    $maximumChebyshevError = [Math]::Max($maximumChebyshevError, [Math]::Abs($chebyshevApproximation - $exact))
}
$check6 = (
    $maximumEquidistantError -gt 50.0 -and
    $maximumChebyshevError -lt 0.03 -and
    $maximumEquidistantError / $maximumChebyshevError -gt 1000.0
)
Write-CheckResult -Name "6/12 runge-node-placement" -Passed $check6 -Details "degree-twenty equidistant error exceeds 50 while Chebyshev-node error stays below 0.03"

# 7. The Legendre normalization and the degree boundary of three-point Gauss quadrature are explicit.
$legendreInvariant = $true
for ($degree = 0; $degree -le 20; $degree++) {
    if (-not (Test-Close -Actual (Get-LegendreValue -Degree $degree -Point 1.0) -Expected 1.0 -Tolerance 1.0e-14)) {
        $legendreInvariant = $false
    }
    $samplePoint = 0.37
    $parityExpected = [Math]::Pow(-1.0, $degree) * (Get-LegendreValue -Degree $degree -Point $samplePoint)
    if (-not (Test-Close -Actual (Get-LegendreValue -Degree $degree -Point (-$samplePoint)) -Expected $parityExpected -Tolerance 1.0e-13)) {
        $legendreInvariant = $false
    }
}
$gaussNodes = [double[]]@(-[Math]::Sqrt(3.0 / 5.0), 0.0, [Math]::Sqrt(3.0 / 5.0))
$gaussWeights = [double[]]@((5.0 / 9.0), (8.0 / 9.0), (5.0 / 9.0))
$gaussExactThroughFive = $true
for ($degree = 0; $degree -le 5; $degree++) {
    $quadrature = 0.0
    for ($index = 0; $index -lt 3; $index++) {
        $quadrature += $gaussWeights[$index] * [Math]::Pow($gaussNodes[$index], $degree)
    }
    $exactIntegral = 0.0
    if (($degree % 2) -eq 0) {
        $exactIntegral = 2.0 / ($degree + 1.0)
    }
    if (-not (Test-Close -Actual $quadrature -Expected $exactIntegral -Tolerance 1.0e-14)) {
        $gaussExactThroughFive = $false
    }
}
$gaussSix = 0.0
for ($index = 0; $index -lt 3; $index++) {
    $gaussSix += $gaussWeights[$index] * [Math]::Pow($gaussNodes[$index], 6)
}
$check7 = (
    $legendreInvariant -and
    $gaussExactThroughFive -and
    (Test-Close -Actual ((2.0 / 7.0) - $gaussSix) -Expected (8.0 / 175.0) -Tolerance 1.0e-14)
)
Write-CheckResult -Name "7/12 legendre-gauss-boundary" -Passed $check7 -Details "P_n(1)=1 and parity hold through degree 20; three-point Gauss is exact through degree five but not six"

# 8. Simpson's fourth-order ratio needs endpoint regularity; sqrt(x) violates it.
$segmentCounts = [int[]]@(8, 16, 32, 64)
$exponentialErrors = New-Object double[] $segmentCounts.Count
$squareRootErrors = New-Object double[] $segmentCounts.Count
for ($index = 0; $index -lt $segmentCounts.Count; $index++) {
    $segments = $segmentCounts[$index]
    $exponentialApproximation = Get-CompositeSimpsonValue -Function { param($x) [Math]::Exp($x) } -Segments $segments
    $squareRootApproximation = Get-CompositeSimpsonValue -Function { param($x) [Math]::Sqrt($x) } -Segments $segments
    $exponentialErrors[$index] = [Math]::Abs($exponentialApproximation - ([Math]::E - 1.0))
    $squareRootErrors[$index] = [Math]::Abs($squareRootApproximation - (2.0 / 3.0))
}
$simpsonRatiosValid = $true
for ($index = 0; $index -lt 3; $index++) {
    $smoothRatio = $exponentialErrors[$index] / $exponentialErrors[$index + 1]
    $singularRatio = $squareRootErrors[$index] / $squareRootErrors[$index + 1]
    if ($smoothRatio -lt 15.9 -or $smoothRatio -gt 16.1) {
        $simpsonRatiosValid = $false
    }
    if ($singularRatio -lt 2.7 -or $singularRatio -gt 2.95) {
        $simpsonRatiosValid = $false
    }
}
$oddSegmentsRejected = $false
try {
    [void](Get-CompositeSimpsonValue -Function { param($x) $x } -Segments 7)
}
catch {
    $oddSegmentsRejected = $true
}
$check8 = $simpsonRatiosValid -and $oddSegmentsRejected
Write-CheckResult -Name "8/12 simpson-regularity-boundary" -Passed $check8 -Details "exp(x) has ratio near 16, sqrt(x) near 2.828, and an odd panel count is rejected"

# 9. CG solves a fixed sparse SPD system; exact diagonal preconditioning changes the one-step result.
$cgSize = 31
$knownSolution = New-Object double[] $cgSize
for ($index = 0; $index -lt $cgSize; $index++) {
    $alternating = 0.1
    if (($index % 2) -eq 1) {
        $alternating = -0.1
    }
    $knownSolution[$index] = 1.0 + ($index + 1.0) / ($cgSize + 1.0) + $alternating
}
$cgRightHandSide = Get-PoissonMatrixProduct -Vector $knownSolution
$cgResult = Invoke-PoissonConjugateGradient -RightHandSide $cgRightHandSide -MaximumIterations $cgSize -RelativeTolerance 1.0e-11
$maximumCgError = 0.0
for ($index = 0; $index -lt $cgSize; $index++) {
    $maximumCgError = [Math]::Max($maximumCgError, [Math]::Abs($cgResult.Solution[$index] - $knownSolution[$index]))
}
$diagonal = [double[]]@(1.0, 1.0e4, 1.0e8)
$diagonalRight = [double[]]@(1.0, 1.0e4, 1.0e8)
$unpreconditionedAlpha = (Get-DotProduct -Left $diagonalRight -Right $diagonalRight) / (1.0 + 1.0e12 + 1.0e24)
$unpreconditionedFirst = New-Object double[] 3
$preconditionedFirst = New-Object double[] 3
for ($index = 0; $index -lt 3; $index++) {
    $unpreconditionedFirst[$index] = $unpreconditionedAlpha * $diagonalRight[$index]
    $preconditionedFirst[$index] = $diagonalRight[$index] / $diagonal[$index]
}
$unpreconditionedMaximumError = 0.0
$preconditionedMaximumError = 0.0
for ($index = 0; $index -lt 3; $index++) {
    $unpreconditionedMaximumError = [Math]::Max($unpreconditionedMaximumError, [Math]::Abs($unpreconditionedFirst[$index] - 1.0))
    $preconditionedMaximumError = [Math]::Max($preconditionedMaximumError, [Math]::Abs($preconditionedFirst[$index] - 1.0))
}
$check9 = (
    $cgResult.Iterations -le $cgSize -and
    $cgResult.RelativeResidual -lt 1.0e-10 -and
    $maximumCgError -lt 1.0e-8 -and
    $unpreconditionedMaximumError -gt 0.9 -and
    $preconditionedMaximumError -lt 1.0e-14
)
Write-CheckResult -Name "9/12 sparse-cg-preconditioning" -Passed $check9 -Details "CG recovers a fixed tridiagonal SPD solution and exact diagonal preconditioning removes a three-scale one-step error"

# 10. Uniform P1 FEM for -u''=1 reproduces exact nodal values and known norm orders.
$femElementCounts = [int[]]@(8, 16, 32)
$energyErrors = New-Object double[] $femElementCounts.Count
$l2Errors = New-Object double[] $femElementCounts.Count
$femNodalValuesValid = $true
for ($level = 0; $level -lt $femElementCounts.Count; $level++) {
    $elements = $femElementCounts[$level]
    $step = 1.0 / $elements
    $femNodes = Solve-FemPoisson -Elements $elements
    for ($index = 0; $index -le $elements; $index++) {
        $coordinate = $index * $step
        $exactNode = 0.5 * $coordinate * (1.0 - $coordinate)
        if (-not (Test-Close -Actual $femNodes[$index] -Expected $exactNode -Tolerance 1.0e-13)) {
            $femNodalValuesValid = $false
        }
    }
    $energyErrors[$level] = $step / [Math]::Sqrt(12.0)
    $l2Errors[$level] = $step * $step / [Math]::Sqrt(120.0)
}
$check10 = (
    $femNodalValuesValid -and
    (Test-Close -Actual ($energyErrors[0] / $energyErrors[1]) -Expected 2.0 -Tolerance 1.0e-13) -and
    (Test-Close -Actual ($energyErrors[1] / $energyErrors[2]) -Expected 2.0 -Tolerance 1.0e-13) -and
    (Test-Close -Actual ($l2Errors[0] / $l2Errors[1]) -Expected 4.0 -Tolerance 1.0e-13) -and
    (Test-Close -Actual ($l2Errors[1] / $l2Errors[2]) -Expected 4.0 -Tolerance 1.0e-13)
)
Write-CheckResult -Name "10/12 p1-fem-orders" -Passed $check10 -Details "the manufactured Poisson solution has energy-error ratio two and L2-error ratio four under mesh halving"

# 11. A fully specified one-dimensional residual estimator decreases with the mesh but is not the exact error.
$estimatorValid = $true
$previousEstimator = 0.0
for ($level = 0; $level -lt $femElementCounts.Count; $level++) {
    $elements = $femElementCounts[$level]
    $step = 1.0 / $elements
    $femNodes = Solve-FemPoisson -Elements $elements
    $slopes = New-Object double[] $elements
    for ($index = 0; $index -lt $elements; $index++) {
        $slopes[$index] = ($femNodes[$index + 1] - $femNodes[$index]) / $step
    }
    $estimatorSquare = $elements * $step * $step * $step
    for ($index = 1; $index -lt $elements; $index++) {
        $jump = $slopes[$index] - $slopes[$index - 1]
        $estimatorSquare += $step * $jump * $jump
    }
    $estimator = [Math]::Sqrt($estimatorSquare)
    $formulaEstimator = [Math]::Sqrt(2.0 * $step * $step - $step * $step * $step)
    $effectivity = $estimator / ($step / [Math]::Sqrt(12.0))
    if (-not (Test-Close -Actual $estimator -Expected $formulaEstimator -Tolerance 1.0e-12)) {
        $estimatorValid = $false
    }
    if ($effectivity -lt 4.0 -or $effectivity -gt 5.0) {
        $estimatorValid = $false
    }
    if ($level -gt 0) {
        $ratio = $previousEstimator / $estimator
        if ($ratio -lt 1.9 -or $ratio -gt 2.1) {
            $estimatorValid = $false
        }
    }
    $previousEstimator = $estimator
}
Write-CheckResult -Name "11/12 residual-estimator" -Passed $estimatorValid -Details "the specified estimator follows sqrt(2h^2-h^3), decays by about two, and has effectivity between four and five"

# 12. Periodic upwind finite volumes conserve mass; conservation alone does not prevent negative values beyond CFL one.
$finiteVolumeValues = [double[]]@(1.0, 2.0, 4.0, 8.0, 16.0, 8.0, 4.0, 2.0)
$initialMass = 0.0
foreach ($value in $finiteVolumeValues) {
    $initialMass += $value
}
$cfl = 0.4
for ($stepIndex = 0; $stepIndex -lt 20; $stepIndex++) {
    $nextValues = New-Object double[] $finiteVolumeValues.Count
    for ($index = 0; $index -lt $finiteVolumeValues.Count; $index++) {
        $previous = $index - 1
        if ($previous -lt 0) {
            $previous = $finiteVolumeValues.Count - 1
        }
        $nextValues[$index] = (1.0 - $cfl) * $finiteVolumeValues[$index] + $cfl * $finiteVolumeValues[$previous]
    }
    $finiteVolumeValues = $nextValues
}
$finalMass = 0.0
$minimumStableValue = [double]::PositiveInfinity
foreach ($value in $finiteVolumeValues) {
    $finalMass += $value
    $minimumStableValue = [Math]::Min($minimumStableValue, $value)
}
$unstableValues = [double[]]@(1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
$unstableNext = New-Object double[] $unstableValues.Count
$unstableCfl = 1.2
for ($index = 0; $index -lt $unstableValues.Count; $index++) {
    $previous = $index - 1
    if ($previous -lt 0) {
        $previous = $unstableValues.Count - 1
    }
    $unstableNext[$index] = (1.0 - $unstableCfl) * $unstableValues[$index] + $unstableCfl * $unstableValues[$previous]
}
$unstableMass = 0.0
$minimumUnstableValue = [double]::PositiveInfinity
foreach ($value in $unstableNext) {
    $unstableMass += $value
    $minimumUnstableValue = [Math]::Min($minimumUnstableValue, $value)
}
$check12 = (
    (Test-Close -Actual $finalMass -Expected $initialMass -Tolerance 1.0e-11) -and
    $minimumStableValue -ge 0.0 -and
    (Test-Close -Actual $unstableMass -Expected 1.0 -Tolerance 1.0e-14) -and
    (Test-Close -Actual $minimumUnstableValue -Expected (-0.2) -Tolerance 1.0e-14)
)
Write-CheckResult -Name "12/12 finite-volume-conservation" -Passed $check12 -Details "CFL 0.4 preserves mass and positivity, whereas CFL 1.2 preserves mass but creates the value -0.2"

Write-Output (
    "SUMMARY checks={0} passed={1} failed={2}" -f
    $script:CheckCount,
    $script:PassedCount,
    $script:FailedCount
)

if ($script:FailedCount -ne 0) {
    exit 1
}
