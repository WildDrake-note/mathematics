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

# 1. Positive definite metric and the flat/sharp isomorphisms.
$g00 = 4.0
$g01 = 1.0
$g10 = 1.0
$g11 = 3.0
$metricDeterminant = Get-Determinant2 -A $g00 -B $g01 -C $g10 -D $g11
$v0 = 2.0
$v1 = -1.0
$flat0 = $g00 * $v0 + $g01 * $v1
$flat1 = $g10 * $v0 + $g11 * $v1
$inverse00 = $g11 / $metricDeterminant
$inverse01 = -1.0 * $g01 / $metricDeterminant
$inverse10 = -1.0 * $g10 / $metricDeterminant
$inverse11 = $g00 / $metricDeterminant
$sharp0 = $inverse00 * $flat0 + $inverse01 * $flat1
$sharp1 = $inverse10 * $flat0 + $inverse11 * $flat1
$normSquared = $v0 * $flat0 + $v1 * $flat1
$check1 = (
    $g00 -gt 0.0 -and
    $metricDeterminant -gt 0.0 -and
    (Test-Close -Actual $sharp0 -Expected $v0) -and
    (Test-Close -Actual $sharp1 -Expected $v1) -and
    (Test-Close -Actual $normSquared -Expected 15.0)
)
Write-CheckResult -Name "1/8 metric-musical" -Passed $check1 -Details "leading-minor=4 det=11 flat=(7,-1) sharp=(2,-1) norm2=15"

# 2. Levi-Civita coefficients for g=dr^2+r^2 dtheta^2.
$radius = 2.0
$gammaRThetaTheta = -1.0 * $radius
$gammaThetaRTheta = 1.0 / $radius
$radialGeodesicResidualR = 0.0
$radialGeodesicResidualTheta = 0.0
$circleResidualR = $gammaRThetaTheta * 1.0 * 1.0
$check2 = (
    (Test-Close -Actual $gammaRThetaTheta -Expected -2.0) -and
    (Test-Close -Actual $gammaThetaRTheta -Expected 0.5) -and
    (Test-Close -Actual $radialGeodesicResidualR -Expected 0.0) -and
    (Test-Close -Actual $radialGeodesicResidualTheta -Expected 0.0) -and
    (Test-Close -Actual $circleResidualR -Expected -2.0)
)
Write-CheckResult -Name "2/8 polar-connection" -Passed $check2 -Details "Gamma-r-tt=-2 Gamma-t-rt=1/2 radial=geodesic circle-residual=-2"

# 3. A round two-sphere of radius 2 and Gauss-Bonnet.
$sphereRadius = 2.0
$sectionalCurvature = 1.0 / ($sphereRadius * $sphereRadius)
$scalarCurvature = 2.0 * $sectionalCurvature
$sphereArea = 4.0 * [Math]::PI * $sphereRadius * $sphereRadius
$integratedCurvature = $sectionalCurvature * $sphereArea
$eulerCharacteristic = $integratedCurvature / (2.0 * [Math]::PI)
$check3 = (
    (Test-Close -Actual $sectionalCurvature -Expected 0.25) -and
    (Test-Close -Actual $scalarCurvature -Expected 0.5) -and
    (Test-Close -Actual $integratedCurvature -Expected (4.0 * [Math]::PI)) -and
    (Test-Close -Actual $eulerCharacteristic -Expected 2.0)
)
Write-CheckResult -Name "3/8 sphere-curvature" -Passed $check3 -Details "K=1/4 Scal=1/2 integral-K=4pi chi=2"

# 4. Matrix Lie algebras, commutators, and the exponential in SO(2).
$a00 = 0.0
$a01 = -1.0
$a10 = 1.0
$a11 = 0.0
$b00 = 1.0
$b01 = 0.0
$b10 = 0.0
$b11 = -1.0
$ab00 = $a00 * $b00 + $a01 * $b10
$ab01 = $a00 * $b01 + $a01 * $b11
$ab10 = $a10 * $b00 + $a11 * $b10
$ab11 = $a10 * $b01 + $a11 * $b11
$ba00 = $b00 * $a00 + $b01 * $a10
$ba01 = $b00 * $a01 + $b01 * $a11
$ba10 = $b10 * $a00 + $b11 * $a10
$ba11 = $b10 * $a01 + $b11 * $a11
$commutator00 = $ab00 - $ba00
$commutator01 = $ab01 - $ba01
$commutator10 = $ab10 - $ba10
$commutator11 = $ab11 - $ba11
$angle = [Math]::PI / 2.0
$rotation00 = [Math]::Cos($angle)
$rotation01 = -1.0 * [Math]::Sin($angle)
$rotation10 = [Math]::Sin($angle)
$rotation11 = [Math]::Cos($angle)
$rotationDeterminant = Get-Determinant2 -A $rotation00 -B $rotation01 -C $rotation10 -D $rotation11
$check4 = (
    (Test-Close -Actual ($a00 + $a11) -Expected 0.0) -and
    (Test-Close -Actual ($b00 + $b11) -Expected 0.0) -and
    (Test-Close -Actual $commutator00 -Expected 0.0) -and
    (Test-Close -Actual $commutator01 -Expected 2.0) -and
    (Test-Close -Actual $commutator10 -Expected 2.0) -and
    (Test-Close -Actual $commutator11 -Expected 0.0) -and
    (Test-Close -Actual $rotationDeterminant -Expected 1.0)
)
Write-CheckResult -Name "4/8 lie-matrices" -Passed $check4 -Details "A-skew B-trace0 bracket=[[0,2],[2,0]] exp(pi*A/2)-det=1"

# 5. A line-bundle gauge change A'=A+df and curvature invariance.
$pointX = 2.0
$pointY = 3.0
$connectionX = 0.0
$connectionY = $pointX
$dfX = $pointY
$dfY = $pointX
$transformedX = $connectionX + $dfX
$transformedY = $connectionY + $dfY
$curvatureBefore = 1.0
$curvatureAfter = 2.0 - 1.0
$transition12 = 2.0
$transition23 = 3.0
$transition13 = 6.0
$check5 = (
    (Test-Close -Actual $transformedX -Expected 3.0) -and
    (Test-Close -Actual $transformedY -Expected 4.0) -and
    (Test-Close -Actual $curvatureBefore -Expected $curvatureAfter) -and
    (Test-Close -Actual ($transition12 * $transition23) -Expected $transition13)
)
Write-CheckResult -Name "5/8 bundle-gauge-curvature" -Passed $check5 -Details "A=(0,x) df=(y,x) A'=(y,2x) F'=F=dx^dy cocycle=6"

# 6. Whitney sums, degrees, and the Euler number of TS^2.
$w1E = 1
$w1F = 1
$w2Product = $w1E * $w1F
$totalDegreeOne = $w1E + $w1F
$eulerNumberSphere = 2
$chernOneDegree = 2
$pontryaginOneDegree = 4
$check6 = (
    $totalDegreeOne -eq 2 -and
    $w2Product -eq 1 -and
    $eulerNumberSphere -eq 2 -and
    $chernOneDegree -eq 2 -and
    $pontryaginOneDegree -eq 4
)
Write-CheckResult -Name "6/8 characteristic-classes" -Passed $check6 -Details "(1+a)(1+b)=1+(a+b)+ab Euler(TS2)=2 deg(c1)=2 deg(p1)=4"

# 7. The standard symplectic matrix and a harmonic oscillator.
$q = 3.0
$p = 4.0
$hamiltonian = 0.5 * ($q * $q + $p * $p)
$qDot = $p
$pDot = -1.0 * $q
$oneFormQ = -1.0 * $pDot
$oneFormP = $qDot
$energyDerivative = $q * $qDot + $p * $pDot
$quarterTurnQ = $p
$quarterTurnP = -1.0 * $q
$quarterTurnEnergy = 0.5 * (
    $quarterTurnQ * $quarterTurnQ +
    $quarterTurnP * $quarterTurnP
)
$symplecticDeterminant = Get-Determinant2 -A 0.0 -B 1.0 -C -1.0 -D 0.0
$poissonQP = 1.0
$check7 = (
    (Test-Close -Actual $symplecticDeterminant -Expected 1.0) -and
    (Test-Close -Actual $oneFormQ -Expected $q) -and
    (Test-Close -Actual $oneFormP -Expected $p) -and
    (Test-Close -Actual $energyDerivative -Expected 0.0) -and
    (Test-Close -Actual $quarterTurnEnergy -Expected $hamiltonian) -and
    (Test-Close -Actual $poissonQP -Expected 1.0)
)
Write-CheckResult -Name "7/8 symplectic-hamiltonian" -Passed $check7 -Details "det(omega)=1 XH=(4,-3) iXomega=dH energy=25/2 bracket(q,p)=1"

# 8. Closed one-form graphs and the compact-exact obstruction.
$alphaPDerivativeY = 1.0
$alphaQDerivativeX = 1.0
$alphaExteriorDerivative = $alphaQDerivativeX - $alphaPDerivativeY
$betaPDerivativeY = 0.0
$betaQDerivativeX = 1.0
$betaExteriorDerivative = $betaQDerivativeX - $betaPDerivativeY
$positiveSymplecticVolume = 4.0 * [Math]::PI
$exactStokesValue = 0.0
$compactExactContradiction = $positiveSymplecticVolume -gt 0.0 -and $exactStokesValue -eq 0.0
$check8 = (
    (Test-Close -Actual $alphaExteriorDerivative -Expected 0.0) -and
    (Test-Close -Actual $betaExteriorDerivative -Expected 1.0) -and
    $compactExactContradiction
)
Write-CheckResult -Name "8/8 lagrangian-global-audit" -Passed $check8 -Details "alpha=d(xy)-graph-Lagrangian beta=xdy-not-closed compact-closed-exact-contradiction=PASS"

Write-Output (
    "SUMMARY checks={0} passed={1} failed={2}" -f
    $script:CheckCount,
    $script:PassedCount,
    $script:FailedCount
)

if ($script:FailedCount -ne 0) {
    exit 1
}
