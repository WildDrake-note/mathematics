[CmdletBinding()]
param()

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$data = @(1, 0, 1, 1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1)
$alpha = 0.05
$nullProbability = 0.5
$priorA = 1
$priorB = 1

function Get-BinomialCoefficient {
    param(
        [Parameter(Mandatory = $true)][int]$N,
        [Parameter(Mandatory = $true)][int]$K
    )

    if ($K -lt 0 -or $K -gt $N) {
        return 0.0
    }
    $K = [Math]::Min($K, $N - $K)
    $value = 1.0
    for ($i = 1; $i -le $K; $i++) {
        $value *= ($N - $K + $i) / $i
    }
    return $value
}

function Get-BinomialUpperTail {
    param(
        [Parameter(Mandatory = $true)][int]$N,
        [Parameter(Mandatory = $true)][int]$From,
        [Parameter(Mandatory = $true)][double]$Probability
    )

    $sum = 0.0
    for ($k = $From; $k -le $N; $k++) {
        $sum += (Get-BinomialCoefficient -N $N -K $k) *
            [Math]::Pow($Probability, $k) *
            [Math]::Pow(1.0 - $Probability, $N - $k)
    }
    return $sum
}

function Get-RegularizedBetaForIntegers {
    param(
        [Parameter(Mandatory = $true)][double]$X,
        [Parameter(Mandatory = $true)][int]$A,
        [Parameter(Mandatory = $true)][int]$B
    )

    if ($X -le 0.0) {
        return 0.0
    }
    if ($X -ge 1.0) {
        return 1.0
    }

    # For positive integer A and B, I_x(A,B) is a binomial upper-tail probability.
    return Get-BinomialUpperTail -N ($A + $B - 1) -From $A -Probability $X
}

function Get-BetaQuantileForIntegers {
    param(
        [Parameter(Mandatory = $true)][double]$Probability,
        [Parameter(Mandatory = $true)][int]$A,
        [Parameter(Mandatory = $true)][int]$B
    )

    $low = 0.0
    $high = 1.0
    for ($iteration = 0; $iteration -lt 100; $iteration++) {
        $middle = ($low + $high) / 2.0
        $cdf = Get-RegularizedBetaForIntegers -X $middle -A $A -B $B
        if ($cdf -lt $Probability) {
            $low = $middle
        }
        else {
            $high = $middle
        }
    }
    return ($low + $high) / 2.0
}

function Assert-Close {
    param(
        [Parameter(Mandatory = $true)][double]$Actual,
        [Parameter(Mandatory = $true)][double]$Expected,
        [Parameter(Mandatory = $true)][double]$Tolerance,
        [Parameter(Mandatory = $true)][string]$Label
    )

    if ([Math]::Abs($Actual - $Expected) -gt $Tolerance) {
        throw ('Verification failed: {0}' -f $Label)
    }
}

$n = $data.Count
$successes = ($data | Measure-Object -Sum).Sum
$failures = $n - $successes
$estimate = $successes / [double]$n
$likelihoodAtEstimate = [Math]::Pow($estimate, $successes) *
    [Math]::Pow(1.0 - $estimate, $failures)

$equalTailPValue = [Math]::Min(
    1.0,
    2.0 * (Get-BinomialUpperTail -N $n -From $successes -Probability $nullProbability)
)

$z = 1.959963984540054
$zSquared = $z * $z
$wilsonDenominator = 1.0 + $zSquared / $n
$wilsonCenter = ($estimate + $zSquared / (2.0 * $n)) / $wilsonDenominator
$wilsonHalfWidth = $z / $wilsonDenominator *
    [Math]::Sqrt(
        $estimate * (1.0 - $estimate) / $n +
        $zSquared / (4.0 * $n * $n)
    )
$wilsonLower = $wilsonCenter - $wilsonHalfWidth
$wilsonUpper = $wilsonCenter + $wilsonHalfWidth

$posteriorA = $priorA + $successes
$posteriorB = $priorB + $failures
$posteriorMean = $posteriorA / [double]($posteriorA + $posteriorB)
$credibleLower = Get-BetaQuantileForIntegers -Probability ($alpha / 2.0) -A $posteriorA -B $posteriorB
$credibleUpper = Get-BetaQuantileForIntegers -Probability (1.0 - $alpha / 2.0) -A $posteriorA -B $posteriorB

Assert-Close -Actual $estimate -Expected 0.65 -Tolerance 1e-12 -Label 'sample proportion'
Assert-Close -Actual $equalTailPValue -Expected 0.26317596435546875 -Tolerance 1e-12 -Label 'equal-tail p-value'
Assert-Close -Actual $posteriorMean -Expected (7.0 / 11.0) -Tolerance 1e-12 -Label 'posterior mean'

$invariant = [System.Globalization.CultureInfo]::InvariantCulture
Write-Output ('n={0}, successes={1}, failures={2}' -f $n, $successes, $failures)
Write-Output ('mle={0}' -f $estimate.ToString('F6', $invariant))
Write-Output ('likelihood_at_mle={0}' -f $likelihoodAtEstimate.ToString('G12', $invariant))
Write-Output ('equal_tail_p_value={0}' -f $equalTailPValue.ToString('F9', $invariant))
Write-Output (
    'wilson_95=[{0}, {1}]' -f
    $wilsonLower.ToString('F6', $invariant),
    $wilsonUpper.ToString('F6', $invariant)
)
Write-Output ('posterior=Beta({0},{1})' -f $posteriorA, $posteriorB)
Write-Output ('posterior_mean_and_predictive={0}' -f $posteriorMean.ToString('F6', $invariant))
Write-Output (
    'central_credible_95=[{0}, {1}]' -f
    $credibleLower.ToString('F6', $invariant),
    $credibleUpper.ToString('F6', $invariant)
)
