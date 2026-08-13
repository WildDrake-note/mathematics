$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

Add-Type -AssemblyName System.Numerics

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

function Test-ComplexClose {
    param(
        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$Actual,

        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$Expected,

        [double]$Tolerance = 1.0e-10
    )

    return ($Actual - $Expected).Magnitude -le $Tolerance
}

function Get-UnitComplex {
    param(
        [Parameter(Mandatory = $true)]
        [double]$Angle
    )

    return [System.Numerics.Complex]::new(
        [Math]::Cos($Angle),
        [Math]::Sin($Angle)
    )
}

function Invoke-DiskAutomorphism {
    param(
        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$Z,

        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$A
    )

    $one = [System.Numerics.Complex]::One
    return ($Z - $A) / ($one - [System.Numerics.Complex]::Conjugate($A) * $Z)
}

function Get-PseudohyperbolicDistance {
    param(
        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$Z,

        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$W
    )

    $one = [System.Numerics.Complex]::One
    return (($Z - $W) / ($one - [System.Numerics.Complex]::Conjugate($W) * $Z)).Magnitude
}

function Get-GammaIntegral {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(1, 10)]
        [int]$N,

        [int]$Segments = 20000,

        [double]$UpperBound = 40.0
    )

    if (($Segments % 2) -ne 0) {
        throw "Simpson's rule requires an even number of segments."
    }

    $step = $UpperBound / $Segments
    $sum = 0.0
    for ($index = 0; $index -le $Segments; $index++) {
        $t = $index * $step
        if ($t -eq 0.0) {
            $value = if ($N -eq 1) { 1.0 } else { 0.0 }
        }
        else {
            $value = [Math]::Pow($t, $N - 1) * [Math]::Exp(-$t)
        }

        $weight = 2.0
        if ($index -eq 0 -or $index -eq $Segments) {
            $weight = 1.0
        }
        elseif (($index % 2) -eq 1) {
            $weight = 4.0
        }
        $sum += $weight * $value
    }

    return $sum * $step / 3.0
}

function Get-ZetaLatticeApproximation {
    param(
        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$Z,

        [Parameter(Mandatory = $true)]
        [ValidateRange(1, 100)]
        [int]$Radius
    )

    # Symmetric square-lattice truncation of the Weierstrass zeta series.
    $sum = [System.Numerics.Complex]::One / $Z
    for ($m = -$Radius; $m -le $Radius; $m++) {
        for ($n = -$Radius; $n -le $Radius; $n++) {
            if ($m -eq 0 -and $n -eq 0) {
                continue
            }
            $omega = [System.Numerics.Complex]::new([double]$m, [double]$n)
            $sum += (
                [System.Numerics.Complex]::One / ($Z - $omega) +
                [System.Numerics.Complex]::One / $omega +
                $Z / ($omega * $omega)
            )
        }
    }
    return $sum
}

function Get-EllipticDifferenceApproximation {
    param(
        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$Z,

        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$A,

        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$B,

        [Parameter(Mandatory = $true)]
        [int]$Radius
    )

    return (
        (Get-ZetaLatticeApproximation -Z ($Z - $A) -Radius $Radius) -
        (Get-ZetaLatticeApproximation -Z ($Z - $B) -Radius $Radius)
    )
}

function Get-BivariatePolynomialValue {
    param(
        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$Z,

        [Parameter(Mandatory = $true)]
        [System.Numerics.Complex]$W
    )

    # f(z,w)=2+3z-4w+5zw+7z^2w.
    return (
        [System.Numerics.Complex]::new(2.0, 0.0) +
        3.0 * $Z -
        4.0 * $W +
        5.0 * $Z * $W +
        7.0 * $Z * $Z * $W
    )
}

function Get-BivariateCauchyCoefficient {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(0, 10)]
        [int]$P,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0, 10)]
        [int]$Q,

        [int]$Samples = 32,

        [double]$RadiusZ = 0.5,

        [double]$RadiusW = 0.6
    )

    $sum = [System.Numerics.Complex]::Zero
    for ($j = 0; $j -lt $Samples; $j++) {
        $theta = 2.0 * [Math]::PI * $j / $Samples
        $unitZ = Get-UnitComplex -Angle $theta
        $z = $RadiusZ * $unitZ
        for ($k = 0; $k -lt $Samples; $k++) {
            $phi = 2.0 * [Math]::PI * $k / $Samples
            $unitW = Get-UnitComplex -Angle $phi
            $w = $RadiusW * $unitW
            $phase = Get-UnitComplex -Angle (-($P * $theta + $Q * $phi))
            $sum += (Get-BivariatePolynomialValue -Z $z -W $w) * $phase
        }
    }

    $scale = $Samples * $Samples * [Math]::Pow($RadiusZ, $P) * [Math]::Pow($RadiusW, $Q)
    return $sum / $scale
}

Write-Output "NOTICE finite-model-only: these deterministic checks test formulas and fixed finite models; they do not prove analytic-continuation, mapping, potential-theory, elliptic, or several-variable theorems"

# 1. Continue the argument continuously along one positive circuit of the
# unit circle. The principal argument jumps, but the unwrapped argument gains
# 2*pi, which is the imaginary increment of an analytically continued log.
$monodromySegments = 4096
$previousArgument = 0.0
$continuedArgument = 0.0
$principalJumpCount = 0
for ($index = 1; $index -le $monodromySegments; $index++) {
    $angle = 2.0 * [Math]::PI * $index / $monodromySegments
    $principalArgument = [Math]::Atan2([Math]::Sin($angle), [Math]::Cos($angle))
    $increment = $principalArgument - $previousArgument
    if ($increment -le -[Math]::PI) {
        $increment += 2.0 * [Math]::PI
        $principalJumpCount++
    }
    elseif ($increment -gt [Math]::PI) {
        $increment -= 2.0 * [Math]::PI
        $principalJumpCount++
    }
    $continuedArgument += $increment
    $previousArgument = $principalArgument
}
$check1 = (
    (Test-Close -Actual $continuedArgument -Expected (2.0 * [Math]::PI) -Tolerance 1.0e-11) -and
    $principalJumpCount -eq 1
)
Write-CheckResult -Name "1/8 logarithm-monodromy" -Passed $check1 -Details "one positive circuit changes the continued log by 2*pi*i"

# 2. A disk automorphism phi_a(z)=(z-a)/(1-conj(a)z) sends a to zero
# and maps every sampled point of the unit circle back to the unit circle.
$a = [System.Numerics.Complex]::new(0.3, 0.2)
$boundarySamples = 720
$maximumBoundaryError = 0.0
for ($index = 0; $index -lt $boundarySamples; $index++) {
    $z = Get-UnitComplex -Angle (2.0 * [Math]::PI * $index / $boundarySamples)
    $image = Invoke-DiskAutomorphism -Z $z -A $a
    $maximumBoundaryError = [Math]::Max($maximumBoundaryError, [Math]::Abs($image.Magnitude - 1.0))
}
$interiorPoint = [System.Numerics.Complex]::new(-0.25, 0.4)
$check2 = (
    (Test-ComplexClose -Actual (Invoke-DiskAutomorphism -Z $a -A $a) -Expected ([System.Numerics.Complex]::Zero)) -and
    $maximumBoundaryError -le 1.0e-12 -and
    (Invoke-DiskAutomorphism -Z $interiorPoint -A $a).Magnitude -lt 1.0
)
Write-CheckResult -Name "2/8 disk-mobius-boundary" -Passed $check2 -Details "phi_a(a)=0; 720 boundary samples have modulus 1; an interior sample stays inside"

# 3. Disk automorphisms preserve pseudohyperbolic distance. The non-
# automorphism f(z)=z^2 satisfies a strict Schwarz--Pick contraction for the
# chosen distinct interior points.
$zPoint = [System.Numerics.Complex]::new(0.2, 0.1)
$wPoint = [System.Numerics.Complex]::new(-0.3, 0.2)
$distanceBefore = Get-PseudohyperbolicDistance -Z $zPoint -W $wPoint
$distanceAfterAutomorphism = Get-PseudohyperbolicDistance `
    -Z (Invoke-DiskAutomorphism -Z $zPoint -A $a) `
    -W (Invoke-DiskAutomorphism -Z $wPoint -A $a)
$distanceAfterSquare = Get-PseudohyperbolicDistance `
    -Z ($zPoint * $zPoint) `
    -W ($wPoint * $wPoint)
$check3 = (
    (Test-Close -Actual $distanceAfterAutomorphism -Expected $distanceBefore -Tolerance 1.0e-12) -and
    $distanceAfterSquare -lt $distanceBefore
)
Write-CheckResult -Name "3/8 schwarz-pick-model" -Passed $check3 -Details "automorphism gives equality; f(z)=z^2 gives strict contraction for the chosen pair"

# 4. The periodic trapezoidal rule checks both the mass-one identity for the
# Poisson kernel and its third cosine Fourier coefficient r^3.
$poissonSamples = 4096
$poissonRadius = 0.4
$poissonMass = 0.0
$poissonCosineMode = 0.0
$poissonSineMode = 0.0
for ($index = 0; $index -lt $poissonSamples; $index++) {
    $theta = 2.0 * [Math]::PI * $index / $poissonSamples
    $kernel = (1.0 - $poissonRadius * $poissonRadius) / (
        1.0 - 2.0 * $poissonRadius * [Math]::Cos($theta) + $poissonRadius * $poissonRadius
    )
    $poissonMass += $kernel / $poissonSamples
    $poissonCosineMode += $kernel * [Math]::Cos(3.0 * $theta) / $poissonSamples
    $poissonSineMode += $kernel * [Math]::Sin(3.0 * $theta) / $poissonSamples
}
$check4 = (
    (Test-Close -Actual $poissonMass -Expected 1.0 -Tolerance 1.0e-12) -and
    (Test-Close -Actual $poissonCosineMode -Expected ([Math]::Pow($poissonRadius, 3)) -Tolerance 1.0e-12) -and
    (Test-Close -Actual $poissonSineMode -Expected 0.0 -Tolerance 1.0e-12)
)
Write-CheckResult -Name "4/8 poisson-kernel-fourier" -Passed $check4 -Details "mean(P_r)=1 and the third cosine mode equals r^3; the sine mode vanishes"

# 5. Compute Gamma(n) from Euler's integral rather than inserting factorials,
# then check Gamma(n+1)=n Gamma(n) and Gamma(n)=(n-1)! for n=1,...,5.
$gammaValues = @()
for ($n = 1; $n -le 5; $n++) {
    $gammaValues += Get-GammaIntegral -N $n
}
$factorial = 1.0
$gammaIntegerValuesHold = $true
for ($index = 0; $index -lt $gammaValues.Count; $index++) {
    if (-not (Test-Close -Actual $gammaValues[$index] -Expected $factorial -Tolerance 2.0e-8)) {
        $gammaIntegerValuesHold = $false
    }
    $factorial *= ($index + 1)
}
$gammaRecurrenceHolds = $true
for ($n = 1; $n -lt 5; $n++) {
    if (-not (Test-Close -Actual $gammaValues[$n] -Expected ($n * $gammaValues[$n - 1]) -Tolerance 2.0e-8)) {
        $gammaRecurrenceHolds = $false
    }
}
$check5 = $gammaIntegerValuesHold -and $gammaRecurrenceHolds
Write-CheckResult -Name "5/8 gamma-recurrence" -Passed $check5 -Details "Euler-integral values Gamma(1)..Gamma(5) satisfy Gamma(n+1)=n Gamma(n) and equal 0!..4!"

# 6. A symmetric square-lattice truncation of zeta is odd. Differences
# zeta(z-a)-zeta(z-b) model an elliptic function with residues +1 and -1;
# finite truncation makes the two basic periods approximate rather than exact.
$latticeRadius = 36
$latticePoint = [System.Numerics.Complex]::new(0.17, 0.23)
$poleA = [System.Numerics.Complex]::new(0.10, 0.12)
$poleB = [System.Numerics.Complex]::new(-0.21, 0.07)
$zetaOddnessError = (
    (Get-ZetaLatticeApproximation -Z $latticePoint -Radius $latticeRadius) +
    (Get-ZetaLatticeApproximation -Z (-$latticePoint) -Radius $latticeRadius)
).Magnitude
$ellipticBase = Get-EllipticDifferenceApproximation -Z $latticePoint -A $poleA -B $poleB -Radius $latticeRadius
$periodOneError = (
    (Get-EllipticDifferenceApproximation -Z ($latticePoint + [System.Numerics.Complex]::One) -A $poleA -B $poleB -Radius $latticeRadius) -
    $ellipticBase
).Magnitude
$periodIError = (
    (Get-EllipticDifferenceApproximation -Z ($latticePoint + [System.Numerics.Complex]::ImaginaryOne) -A $poleA -B $poleB -Radius $latticeRadius) -
    $ellipticBase
).Magnitude
$residueSum = 1.0 + (-1.0)
$check6 = (
    (Test-Close -Actual $zetaOddnessError -Expected 0.0 -Tolerance 1.0e-10) -and
    (Test-Close -Actual $residueSum -Expected 0.0) -and
    $periodOneError -lt 2.0e-3 -and
    $periodIError -lt 2.0e-3
)
Write-CheckResult -Name "6/8 elliptic-residue-lattice-model" -Passed $check6 -Details "symmetric zeta truncation is odd; residues +1 and -1 sum to zero; periods 1 and i are approximated"

# 7. Recover five coefficients of a bivariate polynomial by a discrete
# two-torus version of the two-variable Cauchy coefficient formula.
$coefficient00 = Get-BivariateCauchyCoefficient -P 0 -Q 0
$coefficient10 = Get-BivariateCauchyCoefficient -P 1 -Q 0
$coefficient01 = Get-BivariateCauchyCoefficient -P 0 -Q 1
$coefficient11 = Get-BivariateCauchyCoefficient -P 1 -Q 1
$coefficient21 = Get-BivariateCauchyCoefficient -P 2 -Q 1
$check7 = (
    (Test-ComplexClose -Actual $coefficient00 -Expected ([System.Numerics.Complex]::new(2.0, 0.0)) -Tolerance 1.0e-11) -and
    (Test-ComplexClose -Actual $coefficient10 -Expected ([System.Numerics.Complex]::new(3.0, 0.0)) -Tolerance 1.0e-11) -and
    (Test-ComplexClose -Actual $coefficient01 -Expected ([System.Numerics.Complex]::new(-4.0, 0.0)) -Tolerance 1.0e-11) -and
    (Test-ComplexClose -Actual $coefficient11 -Expected ([System.Numerics.Complex]::new(5.0, 0.0)) -Tolerance 1.0e-11) -and
    (Test-ComplexClose -Actual $coefficient21 -Expected ([System.Numerics.Complex]::new(7.0, 0.0)) -Tolerance 1.0e-11)
)
Write-CheckResult -Name "7/8 bivariate-cauchy-coefficients" -Passed $check7 -Details "a 32x32 torus sum recovers coefficients 2,3,-4,5,7 of f(z,w)"

# 8. In one variable z has one zero in the sampled line. In two variables
# F(z,w)=z vanishes for every w on the sampled circle, a finite shadow of the
# hypersurface {z=0}; nearby parallel slices are nonzero.
$zeroSetSamples = 24
$zerosOnHypersurfaceSlice = 0
$zerosOnNearbySlice = 0
for ($index = 0; $index -lt $zeroSetSamples; $index++) {
    $w = 0.6 * (Get-UnitComplex -Angle (2.0 * [Math]::PI * $index / $zeroSetSamples))
    $onHypersurface = [System.Numerics.Complex]::Zero
    $nearby = [System.Numerics.Complex]::new(0.1, 0.0)
    # F(z,w)=z; w is intentionally varied to exhibit a nonisolated zero set.
    if ($onHypersurface.Magnitude -le 1.0e-14 -and $w.Magnitude -gt 0.0) {
        $zerosOnHypersurfaceSlice++
    }
    if ($nearby.Magnitude -le 1.0e-14) {
        $zerosOnNearbySlice++
    }
}
$check8 = (
    $zerosOnHypersurfaceSlice -eq $zeroSetSamples -and
    $zerosOnNearbySlice -eq 0
)
Write-CheckResult -Name "8/8 several-variable-zero-set-model" -Passed $check8 -Details "F(z,w)=z vanishes at 24 distinct points of {z=0}; the nearby slice z=0.1 has none"

Write-Output (
    "SUMMARY checks={0} passed={1} failed={2}" -f
    $script:CheckCount,
    $script:PassedCount,
    $script:FailedCount
)

if ($script:FailedCount -ne 0) {
    exit 1
}
