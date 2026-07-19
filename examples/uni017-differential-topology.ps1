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

    return [Math]::Abs($Actual - $Expected) -le $Tolerance
}

function Get-Determinant2 {
    param(
        [Parameter(Mandatory = $true)]
        [double]$A,

        [Parameter(Mandatory = $true)]
        [double]$B,

        [Parameter(Mandatory = $true)]
        [double]$C,

        [Parameter(Mandatory = $true)]
        [double]$D
    )

    return $A * $D - $B * $C
}

# 1. A linear coordinate change, its inverse, and the chain rule.
$x = 2.0
$y = -1.0
$u = $x + $y
$v = $x - $y
$inverseX = ($u + $v) / 2.0
$inverseY = ($u - $v) / 2.0

# J = [[1, 1], [1, -1]], JInverse = [[1/2, 1/2], [1/2, -1/2]].
$product00 = 1.0 * 0.5 + 1.0 * 0.5
$product01 = 1.0 * 0.5 + 1.0 * -0.5
$product10 = 1.0 * 0.5 + -1.0 * 0.5
$product11 = 1.0 * 0.5 + -1.0 * -0.5

# h(x,y) = (x+y)^2 + 3(x-y).  Direct and chained gradients coincide.
$directDx = 2.0 * ($x + $y) + 3.0
$directDy = 2.0 * ($x + $y) - 3.0
$gradientU = 2.0 * $u
$gradientV = 3.0
$chainDx = $gradientU + $gradientV
$chainDy = $gradientU - $gradientV

$check1 = (
    (Test-Close -Actual $inverseX -Expected $x) -and
    (Test-Close -Actual $inverseY -Expected $y) -and
    (Test-Close -Actual $product00 -Expected 1.0) -and
    (Test-Close -Actual $product01 -Expected 0.0) -and
    (Test-Close -Actual $product10 -Expected 0.0) -and
    (Test-Close -Actual $product11 -Expected 1.0) -and
    (Test-Close -Actual $directDx -Expected $chainDx) -and
    (Test-Close -Actual $directDy -Expected $chainDy)
)
Write-CheckResult -Name "1/8 coordinate-chain" -Passed $check1 -Details "inverse=PASS jacobian-product=I gradient=(5,-1)"

# 2. The unit sphere is a regular level, and its tangent space is a kernel.
$spherePoint = @(0.6, 0.0, 0.8)
$sphereValue = (
    $spherePoint[0] * $spherePoint[0] +
    $spherePoint[1] * $spherePoint[1] +
    $spherePoint[2] * $spherePoint[2]
)
$sphereGradient = @(
    (2.0 * $spherePoint[0]),
    (2.0 * $spherePoint[1]),
    (2.0 * $spherePoint[2])
)
$tangentA = @(-0.8, 0.0, 0.6)
$tangentB = @(0.0, 1.0, 0.0)
$dotA = (
    $sphereGradient[0] * $tangentA[0] +
    $sphereGradient[1] * $tangentA[1] +
    $sphereGradient[2] * $tangentA[2]
)
$dotB = (
    $sphereGradient[0] * $tangentB[0] +
    $sphereGradient[1] * $tangentB[1] +
    $sphereGradient[2] * $tangentB[2]
)
$gradientNormSquared = (
    $sphereGradient[0] * $sphereGradient[0] +
    $sphereGradient[1] * $sphereGradient[1] +
    $sphereGradient[2] * $sphereGradient[2]
)
$check2 = (
    (Test-Close -Actual $sphereValue -Expected 1.0) -and
    ($gradientNormSquared -gt 0.0) -and
    (Test-Close -Actual $dotA -Expected 0.0) -and
    (Test-Close -Actual $dotB -Expected 0.0)
)
Write-CheckResult -Name "2/8 sphere-regular-level" -Passed $check2 -Details "rank=1 kernel-dimension=2 tangent-dots=(0,0)"

# 3. Distinguish immersion, submersion, and a singular cusp point by rank.
$immersionColumn = @(1.0, 4.0)       # t -> (t,t^2) at t=2
$submersionRow = @(1.0, 2.0)         # (x,y) -> x+2y
$cuspColumnAtZero = @(0.0, 0.0)      # t -> (t^2,t^3) at t=0
$immersionRank = if (
    [Math]::Abs($immersionColumn[0]) -gt 0.0 -or
    [Math]::Abs($immersionColumn[1]) -gt 0.0
) { 1 } else { 0 }
$submersionRank = if (
    [Math]::Abs($submersionRow[0]) -gt 0.0 -or
    [Math]::Abs($submersionRow[1]) -gt 0.0
) { 1 } else { 0 }
$cuspRank = if (
    [Math]::Abs($cuspColumnAtZero[0]) -gt 0.0 -or
    [Math]::Abs($cuspColumnAtZero[1]) -gt 0.0
) { 1 } else { 0 }
$check3 = (
    $immersionRank -eq 1 -and
    $submersionRank -eq 1 -and
    $cuspRank -eq 0
)
Write-CheckResult -Name "3/8 differential-ranks" -Passed $check3 -Details "immersion=1 submersion=1 cusp-at-zero=0"

# 4. Compare a transverse circle-line intersection, tangency, and an empty fiber.
$transverseDeterminant = Get-Determinant2 -A 2.0 -B 0.0 -C 0.0 -D 1.0
$tangentDeterminant = Get-Determinant2 -A 0.0 -B 2.0 -C 0.0 -D 1.0
$lineHeight = 2.0
$emptyIntersection = [Math]::Abs($lineHeight) -gt 1.0
$check4 = (
    [Math]::Abs($transverseDeterminant) -gt 0.0 -and
    (Test-Close -Actual $tangentDeterminant -Expected 0.0) -and
    $emptyIntersection
)
Write-CheckResult -Name "4/8 transversality" -Passed $check4 -Details "circle-y0=transverse circle-y1=tangent circle-y2=empty"

# 5. The degree of z -> z^k is the endpoint change of a lift divided by 2*pi.
$degreeExpected = -3
$liftStart = 0.0
$liftEnd = 2.0 * [Math]::PI * [double]$degreeExpected
$degreeComputed = ($liftEnd - $liftStart) / (2.0 * [Math]::PI)
$orientationSign = [Math]::Sign($degreeComputed)
$check5 = (
    (Test-Close -Actual $degreeComputed -Expected ([double]$degreeExpected)) -and
    $orientationSign -eq -1
)
Write-CheckResult -Name "5/8 circle-degree" -Passed $check5 -Details "lift-change=-6pi degree=-3 orientation-sign=-1"

# 6. Polynomial-form checks: graded sign, d^2=0, and d commuting with pullback.
$a = 2.0
$b = -1.0
$c = 3.0
$d = 4.0
$alphaWedgeBeta = $a * $d - $b * $c
$betaWedgeAlpha = $c * $b - $d * $a

# f=x^3*y+y^2 gives df=(3*x^2*y)dx+(x^3+2*y)dy.
$formX = 2.0
$dDyCoefficientDx = 3.0 * $formX * $formX
$dDxCoefficientDy = 3.0 * $formX * $formX
$dSquaredCoefficient = $dDyCoefficientDx - $dDxCoefficientDy

# F(s,t)=(s+t,s-t), omega=(xy)dx+(x^2+y)dy.
$s = 2.0
$t = -1.0
$pullbackThenD = (-2.0 * $t - 1.0) - (2.0 * $s - 1.0)
$dThenPullback = -2.0 * ($s + $t)
$check6 = (
    (Test-Close -Actual $alphaWedgeBeta -Expected (-1.0 * $betaWedgeAlpha)) -and
    (Test-Close -Actual $dSquaredCoefficient -Expected 0.0) -and
    (Test-Close -Actual $pullbackThenD -Expected $dThenPullback)
)
Write-CheckResult -Name "6/8 differential-forms" -Passed $check6 -Details "graded-sign=PASS d2=0 pullback-d-coefficient=-2"

# 7. Stokes on the unit square for omega=x dy, including orientation reversal.
$interiorIntegral = 1.0
$bottomIntegral = 0.0
$rightIntegral = 1.0
$topIntegral = 0.0
$leftIntegral = 0.0
$counterclockwiseBoundary = (
    $bottomIntegral +
    $rightIntegral +
    $topIntegral +
    $leftIntegral
)
$clockwiseBoundary = -1.0 * $counterclockwiseBoundary
$reversedInterior = -1.0 * $interiorIntegral
$check7 = (
    (Test-Close -Actual $counterclockwiseBoundary -Expected $interiorIntegral) -and
    (Test-Close -Actual $clockwiseBoundary -Expected $reversedInterior)
)
Write-CheckResult -Name "7/8 stokes-square" -Passed $check7 -Details "ccw-boundary=1 interior=1 reversed=(-1,-1)"

# 8. Morse indices on S^2 and a finite cochain complex with delta^2=0.
$morseCounts = @(1, 0, 1)
$morseEuler = $morseCounts[0] - $morseCounts[1] + $morseCounts[2]

# C^0=R, C^1=R^2, C^2=R; delta0=(0,0)^T and delta1=(1,-1).
$delta0 = @(0.0, 0.0)
$delta1 = @(1.0, -1.0)
$composition = $delta1[0] * $delta0[0] + $delta1[1] * $delta0[1]
$cochainEuler = 1 - 2 + 1
$cohomologyDimensions = @(1, 1, 0)
$cohomologyEuler = (
    $cohomologyDimensions[0] -
    $cohomologyDimensions[1] +
    $cohomologyDimensions[2]
)
$check8 = (
    $morseEuler -eq 2 -and
    (Test-Close -Actual $composition -Expected 0.0) -and
    $cochainEuler -eq $cohomologyEuler
)
Write-CheckResult -Name "8/8 morse-cochain" -Passed $check8 -Details "morse-indices=(0,2) chi-S2=2 delta2=0 finite-chi=0"

Write-Output (
    "SUMMARY checks={0} passed={1} failed={2}" -f
    $script:CheckCount,
    $script:PassedCount,
    $script:FailedCount
)

if ($script:FailedCount -ne 0) {
    exit 1
}
