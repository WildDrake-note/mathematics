$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$script:CheckCount = 0
$script:PassedCount = 0
$script:FailedCount = 0
$script:Tolerance = 1.0e-10

function Test-Close {
    param(
        [Parameter(Mandatory = $true)]
        [double]$Actual,

        [Parameter(Mandatory = $true)]
        [double]$Expected,

        [double]$Tolerance = $script:Tolerance
    )

    return [Math]::Abs($Actual - $Expected) -le $Tolerance
}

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

function Get-SoftThreshold {
    param(
        [Parameter(Mandatory = $true)]
        [double]$Value,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0.0, [double]::MaxValue)]
        [double]$Threshold
    )

    if ($Value -gt $Threshold) {
        return [double]($Value - $Threshold)
    }
    if ($Value -lt (0.0 - $Threshold)) {
        return [double]($Value + $Threshold)
    }
    return 0.0
}

function Get-IntervalProjection {
    param(
        [Parameter(Mandatory = $true)]
        [double]$Value,

        [Parameter(Mandatory = $true)]
        [double]$Lower,

        [Parameter(Mandatory = $true)]
        [double]$Upper
    )

    if ($Lower -gt $Upper) {
        throw "The lower endpoint must not exceed the upper endpoint."
    }
    return [double][Math]::Min([Math]::Max($Value, $Lower), $Upper)
}

function Get-ScalarCompositeObjective {
    param(
        [Parameter(Mandatory = $true)]
        [double]$X,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0.0, [double]::MaxValue)]
        [double]$Curvature,

        [Parameter(Mandatory = $true)]
        [double]$LinearCoefficient,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0.0, [double]::MaxValue)]
        [double]$Penalty
    )

    return [double](0.5 * $Curvature * $X * $X -
        $LinearCoefficient * $X + $Penalty * [Math]::Abs($X))
}

function Get-ProximalGradientStep {
    param(
        [Parameter(Mandatory = $true)]
        [double]$X,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0.0, [double]::MaxValue)]
        [double]$Curvature,

        [Parameter(Mandatory = $true)]
        [double]$LinearCoefficient,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0.0, [double]::MaxValue)]
        [double]$Penalty,

        [Parameter(Mandatory = $true)]
        [ValidateScript({ $_ -gt 0.0 })]
        [double]$Step
    )

    $gradient = $Curvature * $X - $LinearCoefficient
    $forwardPoint = $X - $Step * $gradient
    return [double](Get-SoftThreshold -Value $forwardPoint -Threshold ($Step * $Penalty))
}

function Get-ProximalGradientMapping {
    param(
        [Parameter(Mandatory = $true)]
        [double]$X,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0.0, [double]::MaxValue)]
        [double]$Curvature,

        [Parameter(Mandatory = $true)]
        [double]$LinearCoefficient,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0.0, [double]::MaxValue)]
        [double]$Penalty,

        [Parameter(Mandatory = $true)]
        [ValidateScript({ $_ -gt 0.0 })]
        [double]$Step
    )

    $next = Get-ProximalGradientStep `
        -X $X `
        -Curvature $Curvature `
        -LinearCoefficient $LinearCoefficient `
        -Penalty $Penalty `
        -Step $Step
    return [double](($X - $next) / $Step)
}

function Get-TwoPointTvSolution {
    param(
        [Parameter(Mandatory = $true)]
        [double]$FirstObservation,

        [Parameter(Mandatory = $true)]
        [double]$SecondObservation,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0.0, [double]::MaxValue)]
        [double]$Penalty
    )

    $mean = 0.5 * ($FirstObservation + $SecondObservation)
    $observedDifference = $SecondObservation - $FirstObservation
    $solutionDifference = Get-SoftThreshold `
        -Value $observedDifference `
        -Threshold (2.0 * $Penalty)

    return [pscustomobject]@{
        First = [double]($mean - 0.5 * $solutionDifference)
        Second = [double]($mean + 0.5 * $solutionDifference)
    }
}

# 1. The proximal map of tau*|x| is soft-thresholding.
$softPositive = Get-SoftThreshold -Value 4.0 -Threshold 1.5
$softNegative = Get-SoftThreshold -Value -4.0 -Threshold 1.5
$softInside = Get-SoftThreshold -Value 1.0 -Threshold 1.5
$check1 = (Test-Close -Actual $softPositive -Expected 2.5) -and
    (Test-Close -Actual $softNegative -Expected -2.5) -and
    (Test-Close -Actual $softInside -Expected 0.0)
Write-CheckResult `
    -Name "1/8 soft-threshold-prox-absolute-value" `
    -Passed $check1 `
    -Details "S_1.5(4)=2.5, S_1.5(-4)=-2.5, and S_1.5(1)=0"

# 2. The proximal map of an interval indicator is Euclidean projection.
$projectLeft = Get-IntervalProjection -Value -3.0 -Lower -1.0 -Upper 2.0
$projectInside = Get-IntervalProjection -Value 0.25 -Lower -1.0 -Upper 2.0
$projectRight = Get-IntervalProjection -Value 4.0 -Lower -1.0 -Upper 2.0
$check2 = (Test-Close -Actual $projectLeft -Expected -1.0) -and
    (Test-Close -Actual $projectInside -Expected 0.25) -and
    (Test-Close -Actual $projectRight -Expected 2.0)
Write-CheckResult `
    -Name "2/8 interval-indicator-projection" `
    -Passed $check2 `
    -Details "projection onto [-1,2] clips only the two exterior points"

# 3. Scalar LASSO is solved by a subgradient optimality condition.
#    Minimize (x-b)^2/2 + lambda*|x| with b=3 and lambda=1.25.
$lassoObservation = 3.0
$lassoPenalty = 1.25
$lassoSolution = Get-SoftThreshold -Value $lassoObservation -Threshold $lassoPenalty
$lassoSubgradient = 1.0
$lassoStationarity = $lassoSolution - $lassoObservation +
    $lassoPenalty * $lassoSubgradient
$check3 = (Test-Close -Actual $lassoSolution -Expected 1.75) -and
    (Test-Close -Actual $lassoStationarity -Expected 0.0)
Write-CheckResult `
    -Name "3/8 scalar-lasso-subgradient-optimality" `
    -Passed $check3 `
    -Details "x*=1.75 and 0=x*-3+1.25 holds with subgradient 1"

# 4. At a minimizer, the proximal-gradient mapping is zero.
$fixedPointStep = 0.5
$mappingAtSolution = Get-ProximalGradientMapping `
    -X $lassoSolution `
    -Curvature 1.0 `
    -LinearCoefficient $lassoObservation `
    -Penalty $lassoPenalty `
    -Step $fixedPointStep
$check4 = Test-Close -Actual $mappingAtSolution -Expected 0.0
Write-CheckResult `
    -Name "4/8 proximal-gradient-mapping-at-solution" `
    -Passed $check4 `
    -Details "the mapping norm is zero at the scalar LASSO minimizer"

# 5. A step no larger than 1/L makes this composite objective nonincreasing.
$curvature = 4.0
$linearCoefficient = 6.0
$penalty = 1.0
$safeStep = 0.2
$iterate = -2.0
$previousObjective = Get-ScalarCompositeObjective `
    -X $iterate `
    -Curvature $curvature `
    -LinearCoefficient $linearCoefficient `
    -Penalty $penalty
$monotone = $true
for ($iteration = 0; $iteration -lt 12; $iteration++) {
    $iterate = Get-ProximalGradientStep `
        -X $iterate `
        -Curvature $curvature `
        -LinearCoefficient $linearCoefficient `
        -Penalty $penalty `
        -Step $safeStep
    $currentObjective = Get-ScalarCompositeObjective `
        -X $iterate `
        -Curvature $curvature `
        -LinearCoefficient $linearCoefficient `
        -Penalty $penalty
    if ($currentObjective -gt ($previousObjective + $script:Tolerance)) {
        $monotone = $false
    }
    $previousObjective = $currentObjective
}
$check5 = $monotone -and ($safeStep -le (1.0 / $curvature))
Write-CheckResult `
    -Name "5/8 lipschitz-step-objective-monotonicity" `
    -Passed $check5 `
    -Details "t=0.2 <= 1/L=0.25 and all 12 recorded objective values are nonincreasing"

# 6. The two-point TV problem has a closed form and explicit KKT witnesses.
#    Minimize ||u-f||_2^2/2 + alpha*|u2-u1|.
$edgeSolution = Get-TwoPointTvSolution `
    -FirstObservation 0.0 `
    -SecondObservation 4.0 `
    -Penalty 1.0
$edgeDual = 1.0
$edgeStationarityFirst = $edgeSolution.First - 0.0 - $edgeDual
$edgeStationaritySecond = $edgeSolution.Second - 4.0 + $edgeDual
$fusedSolution = Get-TwoPointTvSolution `
    -FirstObservation 0.0 `
    -SecondObservation 1.0 `
    -Penalty 1.0
$fusedDual = 0.5
$fusedStationarityFirst = $fusedSolution.First - 0.0 - $fusedDual
$fusedStationaritySecond = $fusedSolution.Second - 1.0 + $fusedDual
$check6 = (Test-Close -Actual $edgeSolution.First -Expected 1.0) -and
    (Test-Close -Actual $edgeSolution.Second -Expected 3.0) -and
    (Test-Close -Actual $edgeStationarityFirst -Expected 0.0) -and
    (Test-Close -Actual $edgeStationaritySecond -Expected 0.0) -and
    (Test-Close -Actual $fusedSolution.First -Expected 0.5) -and
    (Test-Close -Actual $fusedSolution.Second -Expected 0.5) -and
    ([Math]::Abs($fusedDual) -le 1.0) -and
    (Test-Close -Actual $fusedStationarityFirst -Expected 0.0) -and
    (Test-Close -Actual $fusedStationaritySecond -Expected 0.0)
Write-CheckResult `
    -Name "6/8 two-point-tv-closed-form-and-kkt" `
    -Passed $check6 `
    -Details "f=(0,4) gives u=(1,3), while f=(0,1) fuses to u=(0.5,0.5)"

# 7. Stop on an optimality residual, not merely on a small objective change.
$stoppingTolerance = 1.0e-8
$maximumIterations = 100
$stoppingIterate = -2.0
$stoppingIteration = -1
$lastRejectedResidual = [double]::PositiveInfinity
$acceptedResidual = [double]::PositiveInfinity
for ($iteration = 0; $iteration -le $maximumIterations; $iteration++) {
    $mapping = Get-ProximalGradientMapping `
        -X $stoppingIterate `
        -Curvature $curvature `
        -LinearCoefficient $linearCoefficient `
        -Penalty $penalty `
        -Step $safeStep
    $residual = [Math]::Abs($mapping)
    if ($residual -le $stoppingTolerance) {
        $stoppingIteration = $iteration
        $acceptedResidual = $residual
        break
    }
    $lastRejectedResidual = $residual
    $stoppingIterate = Get-ProximalGradientStep `
        -X $stoppingIterate `
        -Curvature $curvature `
        -LinearCoefficient $linearCoefficient `
        -Penalty $penalty `
        -Step $safeStep
}
$knownSolution = ($linearCoefficient - $penalty) / $curvature
$check7 = ($stoppingIteration -ge 1) -and
    ($stoppingIteration -le $maximumIterations) -and
    ($lastRejectedResidual -gt $stoppingTolerance) -and
    ($acceptedResidual -le $stoppingTolerance) -and
    (Test-Close `
        -Actual $stoppingIterate `
        -Expected $knownSolution `
        -Tolerance (($stoppingTolerance / $curvature) + $script:Tolerance))
Write-CheckResult `
    -Name "7/8 mapping-residual-stopping-rule" `
    -Passed $check7 `
    -Details ("stopped at iteration {0} with mapping residual {1:E3}" -f `
        $stoppingIteration, $acceptedResidual)

# 8. Without a safe step-size assumption, descent can fail even for a quadratic.
$boundaryLipschitzConstant = 1.0
$unsafeStep = 2.1
$boundaryStart = 1.0
$boundaryNext = $boundaryStart -
    $unsafeStep * $boundaryLipschitzConstant * $boundaryStart
$boundaryBefore = 0.5 * $boundaryLipschitzConstant *
    $boundaryStart * $boundaryStart
$boundaryAfter = 0.5 * $boundaryLipschitzConstant *
    $boundaryNext * $boundaryNext
$check8 = ($unsafeStep -gt (1.0 / $boundaryLipschitzConstant)) -and
    ($boundaryAfter -gt ($boundaryBefore + $script:Tolerance)) -and
    (Test-Close -Actual $boundaryNext -Expected -1.1) -and
    (Test-Close -Actual $boundaryAfter -Expected 0.605)
Write-CheckResult `
    -Name "8/8 unsafe-step-counterexample" `
    -Passed $check8 `
    -Details "for f(x)=x^2/2 and g=0, t=2.1 sends x=1 to -1.1 and raises f from 0.5 to 0.605"

Write-Output ("SUMMARY checks={0} passed={1} failed={2}" -f `
    $script:CheckCount, $script:PassedCount, $script:FailedCount)

if ($script:FailedCount -ne 0) {
    throw ("Nonsmooth convex checks failed: {0} of {1}." -f `
        $script:FailedCount, $script:CheckCount)
}
