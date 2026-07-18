[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$culture = [System.Globalization.CultureInfo]::InvariantCulture

function Format-Number {
    param([double]$Value)

    return $Value.ToString('G12', $culture)
}

function Get-Energy {
    param(
        [double]$Q,
        [double]$P
    )

    return 0.5 * ($Q * $Q + $P * $P)
}

function Get-ModifiedEnergy {
    param(
        [double]$Q,
        [double]$P,
        [double]$StepSize
    )

    return 0.5 * (
        $Q * $Q +
        $P * $P -
        $StepSize * $Q * $P
    )
}

function Assert-Close {
    param(
        [double]$Actual,
        [double]$Expected,
        [double]$Tolerance,
        [string]$Label
    )

    if ([Math]::Abs($Actual - $Expected) -gt $Tolerance) {
        throw (
            '{0}: expected {1}, actual {2}, tolerance {3}' -f
            $Label,
            (Format-Number $Expected),
            (Format-Number $Actual),
            (Format-Number $Tolerance)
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

function Get-EulerGrowthError {
    param(
        [double]$StepSize,
        [int]$StepCount
    )

    $value = 1.0
    for ($n = 0; $n -lt $StepCount; $n++) {
        $value = $value + $StepSize * $value
    }
    return [Math]::Abs([Math]::E - $value)
}

function Get-Rk4GrowthError {
    param(
        [double]$StepSize,
        [int]$StepCount
    )

    $value = 1.0
    for ($n = 0; $n -lt $StepCount; $n++) {
        $k1 = $value
        $k2 = $value + 0.5 * $StepSize * $k1
        $k3 = $value + 0.5 * $StepSize * $k2
        $k4 = $value + $StepSize * $k3
        $value = $value + ($StepSize / 6.0) * (
            $k1 + 2.0 * $k2 + 2.0 * $k3 + $k4
        )
    }
    return [Math]::Abs([Math]::E - $value)
}

function Get-PoissonMaximumError {
    param([int]$IntervalCount)

    $interiorCount = $IntervalCount - 1
    $meshWidth = 1.0 / $IntervalCount
    $lower = -1.0
    $diagonal = 2.0
    $upper = -1.0
    $cPrime = [double[]]::new($interiorCount)
    $dPrime = [double[]]::new($interiorCount)

    $x = $meshWidth
    $rightHandSide = $meshWidth * $meshWidth *
        [Math]::PI * [Math]::PI * [Math]::Sin([Math]::PI * $x)
    $cPrime[0] = $upper / $diagonal
    $dPrime[0] = $rightHandSide / $diagonal

    for ($j = 1; $j -lt $interiorCount; $j++) {
        $x = ($j + 1) * $meshWidth
        $rightHandSide = $meshWidth * $meshWidth *
            [Math]::PI * [Math]::PI * [Math]::Sin([Math]::PI * $x)
        $denominator = $diagonal - $lower * $cPrime[$j - 1]
        if ($j -lt $interiorCount - 1) {
            $cPrime[$j] = $upper / $denominator
        }
        $dPrime[$j] = (
            $rightHandSide - $lower * $dPrime[$j - 1]
        ) / $denominator
    }

    $solution = [double[]]::new($interiorCount)
    $solution[$interiorCount - 1] = $dPrime[$interiorCount - 1]
    for ($j = $interiorCount - 2; $j -ge 0; $j--) {
        $solution[$j] = $dPrime[$j] - $cPrime[$j] * $solution[$j + 1]
    }

    $maximumError = 0.0
    for ($j = 0; $j -lt $interiorCount; $j++) {
        $x = ($j + 1) * $meshWidth
        $exact = [Math]::Sin([Math]::PI * $x)
        $maximumError = [Math]::Max(
            $maximumError,
            [Math]::Abs($solution[$j] - $exact)
        )
    }
    return $maximumError
}

function Get-PeriodicModeResult {
    param(
        [ValidateSet('heat', 'upwind')][string]$Method,
        [double]$Parameter,
        [int]$StepCount,
        [int]$PointCount = 8
    )

    $values = [double[]]::new($PointCount)
    for ($j = 0; $j -lt $PointCount; $j++) {
        $sign = if (($j % 2) -eq 0) { 1.0 } else { -1.0 }
        $values[$j] = 1.0 + 0.5 * $sign
    }

    for ($n = 0; $n -lt $StepCount; $n++) {
        $nextValues = [double[]]::new($PointCount)
        for ($j = 0; $j -lt $PointCount; $j++) {
            $left = ($j - 1 + $PointCount) % $PointCount
            $right = ($j + 1) % $PointCount
            if ($Method -eq 'heat') {
                $nextValues[$j] = $values[$j] + $Parameter * (
                    $values[$left] -
                    2.0 * $values[$j] +
                    $values[$right]
                )
            }
            else {
                $nextValues[$j] = (
                    (1.0 - $Parameter) * $values[$j] +
                    $Parameter * $values[$left]
                )
            }
        }
        $values = $nextValues
    }

    $minimum = ($values | Measure-Object -Minimum).Minimum
    $maximum = ($values | Measure-Object -Maximum).Maximum
    $sum = ($values | Measure-Object -Sum).Sum
    return [pscustomobject]@{
        Minimum = [double]$minimum
        Maximum = [double]$maximum
        Sum = [double]$sum
    }
}

$stepSize = 0.1
$stepCount = 200

$qEuler = 1.0
$pEuler = 0.0
for ($n = 0; $n -lt $stepCount; $n++) {
    $oldQ = $qEuler
    $oldP = $pEuler
    $qEuler = $oldQ + $stepSize * $oldP
    $pEuler = $oldP - $stepSize * $oldQ
}

$qSymplectic = 1.0
$pSymplectic = 0.0
for ($n = 0; $n -lt $stepCount; $n++) {
    $pSymplectic = $pSymplectic - $stepSize * $qSymplectic
    $qSymplectic = $qSymplectic + $stepSize * $pSymplectic
}

$qRk4 = 1.0
$pRk4 = 0.0
for ($n = 0; $n -lt $stepCount; $n++) {
    $k1Q = $pRk4
    $k1P = -$qRk4

    $k2Q = $pRk4 + 0.5 * $stepSize * $k1P
    $k2P = -($qRk4 + 0.5 * $stepSize * $k1Q)

    $k3Q = $pRk4 + 0.5 * $stepSize * $k2P
    $k3P = -($qRk4 + 0.5 * $stepSize * $k2Q)

    $k4Q = $pRk4 + $stepSize * $k3P
    $k4P = -($qRk4 + $stepSize * $k3Q)

    $qRk4 = $qRk4 + ($stepSize / 6.0) * ($k1Q + 2.0 * $k2Q + 2.0 * $k3Q + $k4Q)
    $pRk4 = $pRk4 + ($stepSize / 6.0) * ($k1P + 2.0 * $k2P + 2.0 * $k3P + $k4P)
}

$stiffLambda = -15.0
$stiffStepSize = 0.2
$stiffStepCount = 10
$stiffEuler = 1.0
$stiffBackwardEuler = 1.0
for ($n = 0; $n -lt $stiffStepCount; $n++) {
    $stiffEuler = (1.0 + $stiffStepSize * $stiffLambda) * $stiffEuler
    $stiffBackwardEuler = $stiffBackwardEuler / (1.0 - $stiffStepSize * $stiffLambda)
}
$stiffExact = [Math]::Exp(
    $stiffLambda * $stiffStepSize * $stiffStepCount
)

$initialEnergy = 0.5
$eulerEnergy = Get-Energy -Q $qEuler -P $pEuler
$symplecticEnergy = Get-Energy -Q $qSymplectic -P $pSymplectic
$symplecticModifiedEnergy = Get-ModifiedEnergy `
    -Q $qSymplectic `
    -P $pSymplectic `
    -StepSize $stepSize
$rk4Energy = Get-Energy -Q $qRk4 -P $pRk4

Assert-Close `
    -Actual $eulerEnergy `
    -Expected (0.5 * [Math]::Pow(1.0 + $stepSize * $stepSize, $stepCount)) `
    -Tolerance 1e-12 `
    -Label 'explicit Euler oscillator energy identity'
Assert-Close `
    -Actual $symplecticModifiedEnergy `
    -Expected $initialEnergy `
    -Tolerance 1e-12 `
    -Label 'symplectic Euler modified energy'
Assert-Close `
    -Actual $stiffEuler `
    -Expected 1024.0 `
    -Tolerance 0.0 `
    -Label 'stiff explicit Euler value'
Assert-Close `
    -Actual $stiffBackwardEuler `
    -Expected ([Math]::Pow(0.25, 10)) `
    -Tolerance 1e-18 `
    -Label 'stiff backward Euler value'

$eulerErrorCoarse = Get-EulerGrowthError -StepSize 0.1 -StepCount 10
$eulerErrorFine = Get-EulerGrowthError -StepSize 0.05 -StepCount 20
$eulerObservedOrder = [Math]::Log(
    $eulerErrorCoarse / $eulerErrorFine,
    2.0
)
$rk4ErrorCoarse = Get-Rk4GrowthError -StepSize 0.05 -StepCount 20
$rk4ErrorFine = Get-Rk4GrowthError -StepSize 0.025 -StepCount 40
$rk4ObservedOrder = [Math]::Log(
    $rk4ErrorCoarse / $rk4ErrorFine,
    2.0
)
Assert-True `
    -Condition ($eulerObservedOrder -gt 0.9 -and $eulerObservedOrder -lt 1.1) `
    -Label 'Euler observed first order'
Assert-True `
    -Condition ($rk4ObservedOrder -gt 3.8 -and $rk4ObservedOrder -lt 4.2) `
    -Label 'RK4 observed fourth order'

$derivativeExact = [Math]::Cos(1.0)
$moderateDifference = (
    [Math]::Sin(1.0 + 1e-5) -
    [Math]::Sin(1.0 - 1e-5)
) / (2e-5)
$tinyDifference = (
    [Math]::Sin(1.0 + 1e-13) -
    [Math]::Sin(1.0 - 1e-13)
) / (2e-13)
$moderateDifferenceError = [Math]::Abs(
    $moderateDifference - $derivativeExact
)
$tinyDifferenceError = [Math]::Abs(
    $tinyDifference - $derivativeExact
)
Assert-True `
    -Condition ($moderateDifferenceError -lt 1e-9) `
    -Label 'moderate centered-difference error'
Assert-True `
    -Condition ($tinyDifferenceError -gt 1e-6) `
    -Label 'roundoff-dominated centered-difference error'

$poissonErrorCoarse = Get-PoissonMaximumError -IntervalCount 8
$poissonErrorFine = Get-PoissonMaximumError -IntervalCount 16
$poissonObservedOrder = [Math]::Log(
    $poissonErrorCoarse / $poissonErrorFine,
    2.0
)
Assert-True `
    -Condition ($poissonObservedOrder -gt 1.9 -and $poissonObservedOrder -lt 2.1) `
    -Label 'Poisson observed second order'

$heatStable = Get-PeriodicModeResult `
    -Method heat `
    -Parameter 0.4 `
    -StepCount 10
$heatUnstable = Get-PeriodicModeResult `
    -Method heat `
    -Parameter 0.6 `
    -StepCount 10
$upwindStable = Get-PeriodicModeResult `
    -Method upwind `
    -Parameter 0.8 `
    -StepCount 10
$upwindUnstable = Get-PeriodicModeResult `
    -Method upwind `
    -Parameter 1.2 `
    -StepCount 10
Assert-Close `
    -Actual $upwindStable.Sum `
    -Expected 8.0 `
    -Tolerance 1e-12 `
    -Label 'stable upwind periodic mass'
Assert-Close `
    -Actual $upwindUnstable.Sum `
    -Expected 8.0 `
    -Tolerance 1e-10 `
    -Label 'unstable upwind periodic mass'
Assert-True `
    -Condition ($heatStable.Maximum -lt 1.01 -and $heatUnstable.Maximum -gt 10.0) `
    -Label 'heat CFL contrast'
Assert-True `
    -Condition ($upwindStable.Maximum -lt 1.01 -and $upwindUnstable.Maximum -gt 10.0) `
    -Label 'upwind CFL contrast'

Write-Output 'harmonic oscillator: q''=p, p''=-q, q(0)=1, p(0)=0'
Write-Output ('h={0}, steps={1}, initial_energy=0.5' -f
    (Format-Number $stepSize),
    $stepCount)
Write-Output ('explicit_euler: q={0}, p={1}, energy={2}' -f
    (Format-Number $qEuler),
    (Format-Number $pEuler),
    (Format-Number $eulerEnergy))
Write-Output ('symplectic_euler: q={0}, p={1}, energy={2}, modified_energy={3}' -f
    (Format-Number $qSymplectic),
    (Format-Number $pSymplectic),
    (Format-Number $symplecticEnergy),
    (Format-Number $symplecticModifiedEnergy))
Write-Output ('classical_rk4: q={0}, p={1}, energy={2}' -f
    (Format-Number $qRk4),
    (Format-Number $pRk4),
    (Format-Number $rk4Energy))
Write-Output ''
Write-Output 'stiff decay: y''=-15y, y(0)=1'
Write-Output ('h={0}, steps={1}, final_time={2}' -f
    (Format-Number $stiffStepSize),
    $stiffStepCount,
    (Format-Number ($stiffStepSize * $stiffStepCount)))
Write-Output ('exact={0}' -f (Format-Number $stiffExact))
Write-Output ('explicit_euler={0}' -f (Format-Number $stiffEuler))
Write-Output ('backward_euler={0}' -f (Format-Number $stiffBackwardEuler))
Write-Output ''
Write-Output 'observed order: y''=y, y(0)=1, t=1'
Write-Output ('explicit_euler: error_h={0}, error_h_over_2={1}, order={2}' -f
    (Format-Number $eulerErrorCoarse),
    (Format-Number $eulerErrorFine),
    (Format-Number $eulerObservedOrder))
Write-Output ('classical_rk4: error_h={0}, error_h_over_2={1}, order={2}' -f
    (Format-Number $rk4ErrorCoarse),
    (Format-Number $rk4ErrorFine),
    (Format-Number $rk4ObservedOrder))
Write-Output ''
Write-Output 'centered difference: derivative of sin(x) at x=1'
Write-Output ('h=1e-5 error={0}' -f (Format-Number $moderateDifferenceError))
Write-Output ('h=1e-13 error={0}' -f (Format-Number $tinyDifferenceError))
Write-Output ''
Write-Output 'Poisson BVP: -u''''=pi^2 sin(pi x), u(0)=u(1)=0'
Write-Output ('N=8 error={0}, N=16 error={1}, order={2}' -f
    (Format-Number $poissonErrorCoarse),
    (Format-Number $poissonErrorFine),
    (Format-Number $poissonObservedOrder))
Write-Output ''
Write-Output 'periodic highest mode: 8 points, 10 steps, initial mass=8'
Write-Output ('heat_ftcs r=0.4: range=[{0},{1}], mass={2}' -f
    (Format-Number $heatStable.Minimum),
    (Format-Number $heatStable.Maximum),
    (Format-Number $heatStable.Sum))
Write-Output ('heat_ftcs r=0.6: range=[{0},{1}], mass={2}' -f
    (Format-Number $heatUnstable.Minimum),
    (Format-Number $heatUnstable.Maximum),
    (Format-Number $heatUnstable.Sum))
Write-Output ('upwind nu=0.8: range=[{0},{1}], mass={2}' -f
    (Format-Number $upwindStable.Minimum),
    (Format-Number $upwindStable.Maximum),
    (Format-Number $upwindStable.Sum))
Write-Output ('upwind nu=1.2: range=[{0},{1}], mass={2}' -f
    (Format-Number $upwindUnstable.Minimum),
    (Format-Number $upwindUnstable.Maximum),
    (Format-Number $upwindUnstable.Sum))
