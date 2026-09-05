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

function Get-CompositeStep {
    param(
        [Parameter(Mandatory = $true)]
        [double]$First,

        [Parameter(Mandatory = $true)]
        [double]$Second,

        [Parameter(Mandatory = $true)]
        [ValidateScript({ $_ -gt 0.0 })]
        [double]$Step
    )

    $firstGradient = $First - 10.0
    $secondGradient = 100.0 * ($Second - 1.0)
    return [pscustomobject]@{
        First = [double](Get-SoftThreshold `
            -Value ($First - $Step * $firstGradient) `
            -Threshold $Step)
        Second = [double](Get-SoftThreshold `
            -Value ($Second - $Step * $secondGradient) `
            -Threshold $Step)
    }
}

function Get-CompositeObjective {
    param(
        [Parameter(Mandatory = $true)]
        [double]$First,

        [Parameter(Mandatory = $true)]
        [double]$Second
    )

    $firstResidual = $First - 10.0
    $secondResidual = $Second - 1.0
    return [double](0.5 * ($firstResidual * $firstResidual +
        100.0 * $secondResidual * $secondResidual) +
        [Math]::Abs($First) + [Math]::Abs($Second))
}

$step = 0.01
$maximumIteration = 80
$optimalFirst = 9.0
$optimalSecond = 0.99
$optimalValue = Get-CompositeObjective `
    -First $optimalFirst `
    -Second $optimalSecond
$initialDistanceSquared = $optimalFirst * $optimalFirst +
    $optimalSecond * $optimalSecond

# 1. The acceleration coefficients satisfy their exact algebraic identity and lower bound.
$coefficient = 1.0
$coefficientChecks = $true
for ($iteration = 1; $iteration -le $maximumIteration; $iteration++) {
    if ($coefficient -lt ((($iteration + 1.0) / 2.0) - $script:Tolerance)) {
        $coefficientChecks = $false
    }
    $nextCoefficient = 0.5 * (1.0 +
        [Math]::Sqrt(1.0 + 4.0 * $coefficient * $coefficient))
    $identityResidual = $nextCoefficient * $nextCoefficient -
        $nextCoefficient - $coefficient * $coefficient
    if ([Math]::Abs($identityResidual) -gt $script:Tolerance) {
        $coefficientChecks = $false
    }
    $coefficient = $nextCoefficient
}
Write-CheckResult `
    -Name "1/4 coefficient-identity-and-growth" `
    -Passed $coefficientChecks `
    -Details "a_(k+1)^2-a_(k+1)=a_k^2 and a_k>=(k+1)/2 for k=1,...,80"

# Run ISTA and standard fixed-step FISTA on one deterministic composite problem.
$istaFirst = 0.0
$istaSecond = 0.0
$fistaPreviousFirst = 0.0
$fistaPreviousSecond = 0.0
$fistaExtrapolatedFirst = 0.0
$fistaExtrapolatedSecond = 0.0
$fistaCoefficient = 1.0
$istaObjectives = @{}
$fistaObjectives = @{}
$fistaPoints = @{}
$rateEnvelopeHolds = $true

for ($iteration = 1; $iteration -le $maximumIteration; $iteration++) {
    $istaPoint = Get-CompositeStep `
        -First $istaFirst `
        -Second $istaSecond `
        -Step $step
    $istaFirst = $istaPoint.First
    $istaSecond = $istaPoint.Second
    $istaObjectives[$iteration] = Get-CompositeObjective `
        -First $istaFirst `
        -Second $istaSecond

    $fistaPoint = Get-CompositeStep `
        -First $fistaExtrapolatedFirst `
        -Second $fistaExtrapolatedSecond `
        -Step $step
    $fistaObjectives[$iteration] = Get-CompositeObjective `
        -First $fistaPoint.First `
        -Second $fistaPoint.Second
    $fistaPoints[$iteration] = $fistaPoint

    $objectiveGap = $fistaObjectives[$iteration] - $optimalValue
    $rateBound = 2.0 * $initialDistanceSquared /
        ($step * ($iteration + 1.0) * ($iteration + 1.0))
    if (($objectiveGap -lt (0.0 - $script:Tolerance)) -or
        ($objectiveGap -gt ($rateBound + $script:Tolerance))) {
        $rateEnvelopeHolds = $false
    }

    $nextCoefficient = 0.5 * (1.0 +
        [Math]::Sqrt(1.0 + 4.0 * $fistaCoefficient * $fistaCoefficient))
    $momentum = ($fistaCoefficient - 1.0) / $nextCoefficient
    $nextExtrapolatedFirst = $fistaPoint.First +
        $momentum * ($fistaPoint.First - $fistaPreviousFirst)
    $nextExtrapolatedSecond = $fistaPoint.Second +
        $momentum * ($fistaPoint.Second - $fistaPreviousSecond)

    $fistaPreviousFirst = $fistaPoint.First
    $fistaPreviousSecond = $fistaPoint.Second
    $fistaExtrapolatedFirst = $nextExtrapolatedFirst
    $fistaExtrapolatedSecond = $nextExtrapolatedSecond
    $fistaCoefficient = $nextCoefficient
}

# 2. The first two points match ISTA, and this example is better at a fixed later count.
$firstPoint = $fistaPoints[1]
$secondPoint = $fistaPoints[2]
$check2 = (Test-Close -Actual $firstPoint.First -Expected 0.09) -and
    (Test-Close -Actual $firstPoint.Second -Expected 0.99) -and
    (Test-Close -Actual $secondPoint.First -Expected 0.1791) -and
    (Test-Close -Actual $secondPoint.Second -Expected 0.99) -and
    (Test-Close -Actual $istaObjectives[20] -Expected 37.58835622207207) -and
    (Test-Close -Actual $fistaObjectives[20] -Expected 20.0487381188877) -and
    ($fistaObjectives[20] -lt $istaObjectives[20])
Write-CheckResult `
    -Name "2/4 fixed-composite-ista-fista-comparison" `
    -Passed $check2 `
    -Details "x1=(0.09,0.99), x2=(0.1791,0.99), and only this fixed example has FISTA objective lower at k=20"

# 3. Every recorded FISTA objective gap lies under the theorem's fixed-step envelope.
Write-CheckResult `
    -Name "3/4 fixed-example-rate-envelope" `
    -Passed $rateEnvelopeHolds `
    -Details "all k=1,...,80 satisfy 0<=F(x_k)-F*<=2||x0-x*||^2/[t(k+1)^2] in this example"

# 4. A valid fixed step does not make the standard FISTA objective monotone.
$increase = $fistaObjectives[38] - $fistaObjectives[37]
$check4 = (Test-Close `
        -Actual $fistaObjectives[37] `
        -Expected 10.495657005973813) -and
    (Test-Close `
        -Actual $fistaObjectives[38] `
        -Expected 10.512855760419471) -and
    ($increase -gt $script:Tolerance) -and
    ($step -le 0.01)
Write-CheckResult `
    -Name "4/4 standard-fista-is-not-monotone" `
    -Passed $check4 `
    -Details ("F(x_38)-F(x_37)={0:E6}>0 even though t=1/L=0.01" -f $increase)

Write-Output ("SUMMARY checks={0} passed={1} failed={2}" -f `
    $script:CheckCount, $script:PassedCount, $script:FailedCount)

if ($script:FailedCount -ne 0) {
    throw ("FISTA checks failed: {0} of {1}." -f `
        $script:FailedCount, $script:CheckCount)
}
