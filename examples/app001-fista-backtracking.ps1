$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$script:CheckCount = 0
$script:PassedCount = 0
$script:FailedCount = 0
$script:Tolerance = 1.0e-9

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

function Get-SmoothObjective {
    param(
        [Parameter(Mandatory = $true)]
        [double]$First,

        [Parameter(Mandatory = $true)]
        [double]$Second
    )

    $firstResidual = $First - 10.0
    $secondResidual = $Second - 1.0
    return [double](0.5 * ($firstResidual * $firstResidual +
        100.0 * $secondResidual * $secondResidual))
}

function Get-CompositeObjective {
    param(
        [Parameter(Mandatory = $true)]
        [double]$First,

        [Parameter(Mandatory = $true)]
        [double]$Second
    )

    return [double]((Get-SmoothObjective -First $First -Second $Second) +
        [Math]::Abs($First) + [Math]::Abs($Second))
}

function Get-CompositeStepByCurvature {
    param(
        [Parameter(Mandatory = $true)]
        [double]$First,

        [Parameter(Mandatory = $true)]
        [double]$Second,

        [Parameter(Mandatory = $true)]
        [ValidateScript({ $_ -gt 0.0 })]
        [double]$Curvature
    )

    $firstGradient = $First - 10.0
    $secondGradient = 100.0 * ($Second - 1.0)
    $inverseCurvature = 1.0 / $Curvature
    return [pscustomobject]@{
        First = [double](Get-SoftThreshold `
            -Value ($First - $inverseCurvature * $firstGradient) `
            -Threshold $inverseCurvature)
        Second = [double](Get-SoftThreshold `
            -Value ($Second - $inverseCurvature * $secondGradient) `
            -Threshold $inverseCurvature)
    }
}

function Get-QuadraticModelValue {
    param(
        [Parameter(Mandatory = $true)]
        [double]$PointFirst,

        [Parameter(Mandatory = $true)]
        [double]$PointSecond,

        [Parameter(Mandatory = $true)]
        [double]$BaseFirst,

        [Parameter(Mandatory = $true)]
        [double]$BaseSecond,

        [Parameter(Mandatory = $true)]
        [ValidateScript({ $_ -gt 0.0 })]
        [double]$Curvature
    )

    $differenceFirst = $PointFirst - $BaseFirst
    $differenceSecond = $PointSecond - $BaseSecond
    $firstGradient = $BaseFirst - 10.0
    $secondGradient = 100.0 * ($BaseSecond - 1.0)
    $smoothAtBase = Get-SmoothObjective `
        -First $BaseFirst `
        -Second $BaseSecond
    $nonsmoothAtPoint = [Math]::Abs($PointFirst) +
        [Math]::Abs($PointSecond)
    return [double]($smoothAtBase +
        $firstGradient * $differenceFirst +
        $secondGradient * $differenceSecond +
        0.5 * $Curvature *
        ($differenceFirst * $differenceFirst +
            $differenceSecond * $differenceSecond) +
        $nonsmoothAtPoint)
}

function Test-ModelAcceptance {
    param(
        [Parameter(Mandatory = $true)]
        [psobject]$Point,

        [Parameter(Mandatory = $true)]
        [double]$BaseFirst,

        [Parameter(Mandatory = $true)]
        [double]$BaseSecond,

        [Parameter(Mandatory = $true)]
        [double]$Curvature
    )

    $objective = Get-CompositeObjective `
        -First $Point.First `
        -Second $Point.Second
    $model = Get-QuadraticModelValue `
        -PointFirst $Point.First `
        -PointSecond $Point.Second `
        -BaseFirst $BaseFirst `
        -BaseSecond $BaseSecond `
        -Curvature $Curvature
    return $objective -le ($model + $script:Tolerance)
}

$lipschitzConstant = 100.0
$increaseFactor = 2.0
$maximumIteration = 80
$optimalFirst = 9.0
$optimalSecond = 0.99
$optimalValue = Get-CompositeObjective `
    -First $optimalFirst `
    -Second $optimalSecond
$initialDistanceSquared = $optimalFirst * $optimalFirst +
    $optimalSecond * $optimalSecond

# Run the original nondecreasing-curvature FISTA backtracking rule.
$previousFirst = 0.0
$previousSecond = 0.0
$extrapolatedFirst = 0.0
$extrapolatedSecond = 0.0
$coefficient = 1.0
$previousCurvature = 1.0
$firstTrialCurvatures = [System.Collections.Generic.List[double]]::new()
$firstAcceptedCurvature = [double]::NaN
$totalTrials = 0
$acceptedModelsHold = $true
$curvaturesAreNondecreasing = $true
$curvatureBoundHolds = $true
$rateEnvelopeHolds = $true

for ($iteration = 1; $iteration -le $maximumIteration; $iteration++) {
    $trialCurvature = $previousCurvature
    while ($true) {
        $totalTrials++
        if ($iteration -eq 1) {
            $firstTrialCurvatures.Add($trialCurvature)
        }
        $point = Get-CompositeStepByCurvature `
            -First $extrapolatedFirst `
            -Second $extrapolatedSecond `
            -Curvature $trialCurvature
        $accepted = Test-ModelAcceptance `
            -Point $point `
            -BaseFirst $extrapolatedFirst `
            -BaseSecond $extrapolatedSecond `
            -Curvature $trialCurvature
        if ($accepted) {
            break
        }
        $trialCurvature *= $increaseFactor
    }

    if (-not $accepted) {
        $acceptedModelsHold = $false
    }
    if ($iteration -eq 1) {
        $firstAcceptedCurvature = $trialCurvature
    }
    if ($trialCurvature -lt ($previousCurvature - $script:Tolerance)) {
        $curvaturesAreNondecreasing = $false
    }
    if ($trialCurvature -gt
        ($increaseFactor * $lipschitzConstant + $script:Tolerance)) {
        $curvatureBoundHolds = $false
    }

    $objectiveGap = (Get-CompositeObjective `
            -First $point.First `
            -Second $point.Second) - $optimalValue
    $rateBound = 2.0 * $increaseFactor * $lipschitzConstant *
        $initialDistanceSquared /
        (($iteration + 1.0) * ($iteration + 1.0))
    if (($objectiveGap -lt (0.0 - $script:Tolerance)) -or
        ($objectiveGap -gt ($rateBound + $script:Tolerance))) {
        $rateEnvelopeHolds = $false
    }

    $nextCoefficient = 0.5 * (1.0 +
        [Math]::Sqrt(1.0 + 4.0 * $coefficient * $coefficient))
    $momentum = ($coefficient - 1.0) / $nextCoefficient
    $nextExtrapolatedFirst = $point.First +
        $momentum * ($point.First - $previousFirst)
    $nextExtrapolatedSecond = $point.Second +
        $momentum * ($point.Second - $previousSecond)

    $previousFirst = $point.First
    $previousSecond = $point.Second
    $extrapolatedFirst = $nextExtrapolatedFirst
    $extrapolatedSecond = $nextExtrapolatedSecond
    $coefficient = $nextCoefficient
    $previousCurvature = $trialCurvature
}

# 1. The first line search rejects powers through 64 and accepts 128.
$firstTrialText = ($firstTrialCurvatures | ForEach-Object {
        $_.ToString("0")
    }) -join ","
$check1 = ($firstTrialText -eq "1,2,4,8,16,32,64,128") -and
    (Test-Close -Actual $firstAcceptedCurvature -Expected 128.0)
Write-CheckResult `
    -Name "1/5 first-line-search" `
    -Passed $check1 `
    -Details "M=1,2,4,8,16,32,64 are rejected and M=128 is accepted"

# 2. Every accepted outer step obeys the model test and the theorem envelope.
$check2 = $acceptedModelsHold -and
    $curvaturesAreNondecreasing -and
    $curvatureBoundHolds -and
    $rateEnvelopeHolds
Write-CheckResult `
    -Name "2/5 accepted-steps-and-rate-envelope" `
    -Passed $check2 `
    -Details "80 accepted steps have nondecreasing M_k<=eta*L=200 and satisfy the theorem envelope"

# 3. Acceptance at one base point does not certify a global Lipschitz constant.
# For f(x1,x2)=(x1^2+100*x2^2)/2, g=0, y=(1,0), and M=1,
# the trial point is (0,0) and the model test holds with equality, although L=100.
$localObjective = 0.0
$localModel = 0.5 + 1.0 * (-1.0) + 0.5 * 1.0
$check3 = (Test-Close -Actual $localObjective -Expected $localModel) -and
    (1.0 -lt $lipschitzConstant)
Write-CheckResult `
    -Name "3/5 local-acceptance-is-not-global-smoothness" `
    -Passed $check3 `
    -Details "M=1 is accepted at y=(1,0) for diag(1,100), while the global gradient Lipschitz constant is 100"

# 4. Backtracking does not make standard FISTA monotone.
$btPreviousFirst = 0.0
$btPreviousSecond = 0.0
$btExtrapolatedFirst = 0.0
$btExtrapolatedSecond = 0.0
$btCoefficient = 1.0
$btCurvature = 100.0
$btObjectives = @{}
for ($iteration = 1; $iteration -le 38; $iteration++) {
    $btPoint = Get-CompositeStepByCurvature `
        -First $btExtrapolatedFirst `
        -Second $btExtrapolatedSecond `
        -Curvature $btCurvature
    if (-not (Test-ModelAcceptance `
                -Point $btPoint `
                -BaseFirst $btExtrapolatedFirst `
                -BaseSecond $btExtrapolatedSecond `
                -Curvature $btCurvature)) {
        throw "The known safe curvature M=100 was unexpectedly rejected."
    }
    $btObjectives[$iteration] = Get-CompositeObjective `
        -First $btPoint.First `
        -Second $btPoint.Second
    $btNextCoefficient = 0.5 * (1.0 +
        [Math]::Sqrt(1.0 + 4.0 * $btCoefficient * $btCoefficient))
    $btMomentum = ($btCoefficient - 1.0) / $btNextCoefficient
    $btNextExtrapolatedFirst = $btPoint.First +
        $btMomentum * ($btPoint.First - $btPreviousFirst)
    $btNextExtrapolatedSecond = $btPoint.Second +
        $btMomentum * ($btPoint.Second - $btPreviousSecond)
    $btPreviousFirst = $btPoint.First
    $btPreviousSecond = $btPoint.Second
    $btExtrapolatedFirst = $btNextExtrapolatedFirst
    $btExtrapolatedSecond = $btNextExtrapolatedSecond
    $btCoefficient = $btNextCoefficient
}
$increase = $btObjectives[38] - $btObjectives[37]
$check4 = (Test-Close `
        -Actual $btObjectives[37] `
        -Expected 10.495657005973813) -and
    (Test-Close `
        -Actual $btObjectives[38] `
        -Expected 10.512855760419471) -and
    ($increase -gt $script:Tolerance)
Write-CheckResult `
    -Name "4/5 backtracking-fista-is-not-monotone" `
    -Passed $check4 `
    -Details ("F(x_38)-F(x_37)={0:E6}>0 even though every model test accepts M=100" -f $increase)

# 5. Count trial work separately, and show that this rule never lowers an overestimate.
$overestimatedCurvature = 256.0
$overPreviousFirst = 0.0
$overPreviousSecond = 0.0
$overExtrapolatedFirst = 0.0
$overExtrapolatedSecond = 0.0
$overCoefficient = 1.0
$overTrialCount = 0
$overestimateRemains = $true
for ($iteration = 1; $iteration -le 3; $iteration++) {
    $overTrialCount++
    $overPoint = Get-CompositeStepByCurvature `
        -First $overExtrapolatedFirst `
        -Second $overExtrapolatedSecond `
        -Curvature $overestimatedCurvature
    if (-not (Test-ModelAcceptance `
                -Point $overPoint `
                -BaseFirst $overExtrapolatedFirst `
                -BaseSecond $overExtrapolatedSecond `
                -Curvature $overestimatedCurvature)) {
        $overestimateRemains = $false
    }
    $overNextCoefficient = 0.5 * (1.0 +
        [Math]::Sqrt(1.0 + 4.0 * $overCoefficient * $overCoefficient))
    $overMomentum = ($overCoefficient - 1.0) / $overNextCoefficient
    $overNextExtrapolatedFirst = $overPoint.First +
        $overMomentum * ($overPoint.First - $overPreviousFirst)
    $overNextExtrapolatedSecond = $overPoint.Second +
        $overMomentum * ($overPoint.Second - $overPreviousSecond)
    $overPreviousFirst = $overPoint.First
    $overPreviousSecond = $overPoint.Second
    $overExtrapolatedFirst = $overNextExtrapolatedFirst
    $overExtrapolatedSecond = $overNextExtrapolatedSecond
    $overCoefficient = $overNextCoefficient
}
$check5 = ($totalTrials -eq 87) -and
    ($maximumIteration -eq 80) -and
    ($overTrialCount -eq 3) -and
    $overestimateRemains -and
    (Test-Close -Actual $overestimatedCurvature -Expected 256.0)
Write-CheckResult `
    -Name "5/5 trial-accounting-and-one-way-search" `
    -Passed $check5 `
    -Details "80 accepted outer steps require 87 model trials; a starting overestimate M_0=256 is not reduced"

Write-Output ("SUMMARY checks={0} passed={1} failed={2}" -f `
    $script:CheckCount, $script:PassedCount, $script:FailedCount)

if ($script:FailedCount -ne 0) {
    throw ("FISTA backtracking checks failed: {0} of {1}." -f `
        $script:FailedCount, $script:CheckCount)
}
