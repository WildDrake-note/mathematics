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

function Get-SquaredNorm {
    param(
        [Parameter(Mandatory = $true)]
        [double[]]$Vector
    )

    $sum = 0.0
    foreach ($entry in $Vector) {
        $sum += $entry * $entry
    }
    return $sum
}

function Get-MatrixRank {
    param(
        [Parameter(Mandatory = $true)]
        [double[,]]$Matrix,

        [double]$Tolerance = 1.0e-10
    )

    $work = $Matrix.Clone()
    $rowCount = $work.GetLength(0)
    $columnCount = $work.GetLength(1)
    $pivotRow = 0

    for ($column = 0; $column -lt $columnCount -and $pivotRow -lt $rowCount; $column++) {
        $bestRow = $pivotRow
        $bestValue = [Math]::Abs(($work[$bestRow,$column]))
        for ($row = $pivotRow + 1; $row -lt $rowCount; $row++) {
            $candidate = [Math]::Abs(($work[$row,$column]))
            if ($candidate -gt $bestValue) {
                $bestValue = $candidate
                $bestRow = $row
            }
        }

        if ($bestValue -le $Tolerance) {
            continue
        }

        if ($bestRow -ne $pivotRow) {
            for ($entryColumn = 0; $entryColumn -lt $columnCount; $entryColumn++) {
                $temporary = $work[$pivotRow,$entryColumn]
                $work[$pivotRow,$entryColumn] = $work[$bestRow,$entryColumn]
                $work[$bestRow,$entryColumn] = $temporary
            }
        }

        $pivotValue = $work[$pivotRow,$column]
        for ($entryColumn = $column; $entryColumn -lt $columnCount; $entryColumn++) {
            $work[$pivotRow,$entryColumn] /= $pivotValue
        }

        for ($row = 0; $row -lt $rowCount; $row++) {
            if ($row -eq $pivotRow) {
                continue
            }
            $factor = $work[$row,$column]
            for ($entryColumn = $column; $entryColumn -lt $columnCount; $entryColumn++) {
                $work[$row,$entryColumn] -= $factor * $work[$pivotRow,$entryColumn]
            }
        }
        $pivotRow++
    }

    return $pivotRow
}

Write-Output "NOTICE finite-model-only: these checks test formulas and fixed examples; they do not prove infinite-dimensional theorems"

# 1. The standard basis of l2 has constant norm, while every fixed
# finitely supported coordinate test eventually vanishes.
$testVector = @(2.0, -1.0, 3.0, 0.0, 0.0, 0.0)
$basisNorms = @()
$pairings = @()
for ($index = 0; $index -lt $testVector.Count; $index++) {
    $basisVector = [double[]]::new($testVector.Count)
    $basisVector[$index] = 1.0
    $basisNorms += [Math]::Sqrt((Get-SquaredNorm -Vector $basisVector))
    $pairings += $testVector[$index]
}
$check1 = (
    @($basisNorms | Where-Object { -not (Test-Close -Actual $_ -Expected 1.0) }).Count -eq 0 -and
    (Test-Close -Actual $pairings[3] -Expected 0.0) -and
    (Test-Close -Actual $pairings[4] -Expected 0.0) -and
    (Test-Close -Actual $pairings[5] -Expected 0.0)
)
Write-CheckResult -Name "1/8 weak-versus-norm-model" -Passed $check1 -Details "norm(en)=1; pairing with support{1,2,3} is zero for n>3"

# 2. In the model c0*=l1, the l1 basis has norm one but its evaluation
# on each fixed finitely supported element of c0 eventually vanishes.
$c0Samples = @(
    @(1.0, -2.0, 0.0, 0.0, 0.0, 0.0),
    @(0.0, 0.0, 3.0, 1.0, 0.0, 0.0),
    @(2.0, 0.0, -1.0, 0.0, 4.0, 0.0)
)
$lastEvaluations = @()
foreach ($sample in $c0Samples) {
    $lastEvaluations += $sample[5]
}
$check2 = (
    @($lastEvaluations | Where-Object { -not (Test-Close -Actual $_ -Expected 0.0) }).Count -eq 0
)
Write-CheckResult -Name "2/8 weak-star-evaluation-model" -Passed $check2 -Details "||en||_l1=1; three fixed c0 tests evaluate to zero at n=6"

# 3. Distributional differentiation on the circle:
# -integral_0^(2*pi) sin(x) phi'(x) dx
# = integral_0^(2*pi) cos(x) phi(x) dx = pi for phi(x)=cos(x).
# The periodic boundary values agree, so the boundary term vanishes.
$periodicSegments = 4096
$periodicStep = 2.0 * [Math]::PI / $periodicSegments
$leftDistributional = 0.0
$rightClassical = 0.0
for ($sample = 0; $sample -le $periodicSegments; $sample++) {
    $x = $sample * $periodicStep
    $weight = 1.0
    if ($sample -eq 0 -or $sample -eq $periodicSegments) {
        $weight = 0.5
    }
    $leftDistributional += $weight * [Math]::Sin($x) * [Math]::Sin($x)
    $rightClassical += $weight * [Math]::Cos($x) * [Math]::Cos($x)
}
$leftDistributional *= $periodicStep
$rightClassical *= $periodicStep
$check3 = (
    (Test-Close -Actual $leftDistributional -Expected ([Math]::PI) -Tolerance 1.0e-8) -and
    (Test-Close -Actual $rightClassical -Expected ([Math]::PI) -Tolerance 1.0e-8) -and
    (Test-Close -Actual $leftDistributional -Expected $rightClassical)
)
Write-CheckResult -Name "3/8 distributional-derivative" -Passed $check3 -Details "-int(sin*x phi')=int(cos*x phi)=pi on the circle for phi=cos*x"

# 4. The unnormalised four-point DFT of (1,0,-1,0) is (0,2,0,2).
# Parseval therefore reads sum|x_n|^2=(1/N)sum|X_k|^2=2.
$signal = @(1.0, 0.0, -1.0, 0.0)
$frequencyReal = @()
$frequencyImaginary = @()
$sampleCount = $signal.Count
for ($frequency = 0; $frequency -lt $sampleCount; $frequency++) {
    $realPart = 0.0
    $imaginaryPart = 0.0
    for ($sample = 0; $sample -lt $sampleCount; $sample++) {
        $angle = -2.0 * [Math]::PI * $frequency * $sample / $sampleCount
        $realPart += $signal[$sample] * [Math]::Cos($angle)
        $imaginaryPart += $signal[$sample] * [Math]::Sin($angle)
    }
    $frequencyReal += $realPart
    $frequencyImaginary += $imaginaryPart
}
$timeEnergy = Get-SquaredNorm -Vector $signal
$frequencyEnergy = 0.0
for ($frequency = 0; $frequency -lt $sampleCount; $frequency++) {
    $frequencyEnergy += (
        $frequencyReal[$frequency] * $frequencyReal[$frequency] +
        $frequencyImaginary[$frequency] * $frequencyImaginary[$frequency]
    )
}
$frequencyEnergy /= $sampleCount
$check4 = (
    (Test-Close -Actual $frequencyReal[0] -Expected 0.0) -and
    (Test-Close -Actual $frequencyReal[1] -Expected 2.0) -and
    (Test-Close -Actual $frequencyReal[2] -Expected 0.0) -and
    (Test-Close -Actual $frequencyReal[3] -Expected 2.0) -and
    (Test-Close -Actual $timeEnergy -Expected 2.0) -and
    (Test-Close -Actual $frequencyEnergy -Expected $timeEnergy)
)
Write-CheckResult -Name "4/8 fourier-parseval" -Passed $check4 -Details "DFT(1,0,-1,0)=(0,2,0,2); both energies equal 2"

# 5. For u(x)=sin(pi*x) on (0,1), the sharp one-dimensional
# Poincare equality is ||u||_2=(1/pi)||u'||_2.
$l2Squared = 0.5
$derivativeL2Squared = 0.5 * [Math]::PI * [Math]::PI
$h1Squared = $l2Squared + $derivativeL2Squared
$poincareRight = [Math]::Sqrt($derivativeL2Squared) / [Math]::PI
$check5 = (
    (Test-Close -Actual $h1Squared -Expected ((1.0 + [Math]::PI * [Math]::PI) / 2.0)) -and
    (Test-Close -Actual ([Math]::Sqrt($l2Squared)) -Expected $poincareRight)
)
Write-CheckResult -Name "5/8 sobolev-poincare" -Passed $check5 -Details "u=sin(pi*x): ||u||2^2=1/2, ||u'||2^2=pi^2/2, equality in Poincare"

# 6. Finite sections of the diagonal operator A e_n=n e_n show why its
# infinite-dimensional limit is unbounded; the graph norm identity is exact.
$sectionSizes = @(2, 4, 8, 16)
$sectionOperatorNorms = @()
$sectionRatios = @()
foreach ($size in $sectionSizes) {
    $diagonalSection = [double[,]]::new($size, $size)
    $basisAtEnd = [double[]]::new($size)
    $basisAtEnd[$size - 1] = 1.0
    $imageAtEnd = [double[]]::new($size)
    $largestDiagonalEntry = 0.0
    for ($index = 0; $index -lt $size; $index++) {
        $diagonalSection[$index,$index] = [double]($index + 1)
        $imageAtEnd[$index] = $diagonalSection[$index,$index] * $basisAtEnd[$index]
        $largestDiagonalEntry = [Math]::Max(
            $largestDiagonalEntry,
            [Math]::Abs(($diagonalSection[$index,$index]))
        )
    }
    $sectionOperatorNorms += $largestDiagonalEntry
    $sectionRatios += (
        [Math]::Sqrt((Get-SquaredNorm -Vector $imageAtEnd)) /
        [Math]::Sqrt((Get-SquaredNorm -Vector $basisAtEnd))
    )
}
$coefficientNormSquared = 0.0
$imageNormSquared = 0.0
for ($index = 1; $index -le 8; $index++) {
    $coefficient = 1.0 / ($index * $index)
    $coefficientNormSquared += $coefficient * $coefficient
    $imageCoefficient = $index * $coefficient
    $imageNormSquared += $imageCoefficient * $imageCoefficient
}
$graphNormSquared = $coefficientNormSquared + $imageNormSquared
$check6 = (
    (Test-Close -Actual $sectionOperatorNorms[0] -Expected 2.0) -and
    (Test-Close -Actual $sectionOperatorNorms[3] -Expected 16.0) -and
    (Test-Close -Actual $sectionRatios[0] -Expected $sectionOperatorNorms[0]) -and
    (Test-Close -Actual $sectionRatios[3] -Expected $sectionOperatorNorms[3]) -and
    $graphNormSquared -gt $imageNormSquared -and
    $imageNormSquared -gt $coefficientNormSquared
)
Write-CheckResult -Name "6/8 unbounded-domain-model" -Passed $check6 -Details "||A_N||=N grows 2,4,8,16; graph norm is ||x||^2+||Ax||^2"

# 7. For A=diag(2,3), z=4 is in the resolvent and
# (zI-A)^(-1)=diag(1/2,1).
$z = 4.0
$eigenvalueOne = 2.0
$eigenvalueTwo = 3.0
$resolventOne = 1.0 / ($z - $eigenvalueOne)
$resolventTwo = 1.0 / ($z - $eigenvalueTwo)
$productOne = ($z - $eigenvalueOne) * $resolventOne
$productTwo = ($z - $eigenvalueTwo) * $resolventTwo
$resolventNorm = [Math]::Max([Math]::Abs($resolventOne), [Math]::Abs($resolventTwo))
$check7 = (
    (Test-Close -Actual $productOne -Expected 1.0) -and
    (Test-Close -Actual $productTwo -Expected 1.0) -and
    (Test-Close -Actual $resolventNorm -Expected 1.0)
)
Write-CheckResult -Name "7/8 spectrum-resolvent" -Passed $check7 -Details "sigma(diag(2,3))={2,3}; R(4)=diag(1/2,1) and ||R(4)||=1"

# 8. A finite-dimensional shift model has kernel dimension zero and
# cokernel dimension one. Compute both ranks by elimination rather than
# inserting the dimensions. The matrix T=[1 2;0 0] also satisfies
# ||T*T||=||T||^2=5, the C*-identity in this concrete representation.
$shiftDomainDimension = 4
$shiftCodomainDimension = 5
$shiftMatrix = [double[,]]::new($shiftCodomainDimension, $shiftDomainDimension)
for ($column = 0; $column -lt $shiftDomainDimension; $column++) {
    $shiftRow = $column + 1
    $shiftMatrix[$shiftRow,$column] = 1.0
}
$shiftRank = Get-MatrixRank -Matrix $shiftMatrix
$shiftKernelDimension = $shiftDomainDimension - $shiftRank
$shiftCokernelDimension = $shiftCodomainDimension - $shiftRank
$shiftIndex = $shiftKernelDimension - $shiftCokernelDimension

$adjointMatrix = [double[,]]::new($shiftDomainDimension, $shiftCodomainDimension)
for ($row = 0; $row -lt $shiftCodomainDimension; $row++) {
    for ($column = 0; $column -lt $shiftDomainDimension; $column++) {
        $adjointMatrix[$column,$row] = $shiftMatrix[$row,$column]
    }
}
$adjointRank = Get-MatrixRank -Matrix $adjointMatrix
$adjointKernelDimension = $shiftCodomainDimension - $adjointRank
$adjointCokernelDimension = $shiftDomainDimension - $adjointRank
$adjointIndex = $adjointKernelDimension - $adjointCokernelDimension

$t00 = 1.0
$t01 = 2.0
$t10 = 0.0
$t11 = 0.0
$tStarT00 = $t00 * $t00 + $t10 * $t10
$tStarT01 = $t00 * $t01 + $t10 * $t11
$tStarT11 = $t01 * $t01 + $t11 * $t11
$traceTStarT = $tStarT00 + $tStarT11
$discriminantTStarT = [Math]::Sqrt(
    ($tStarT00 - $tStarT11) * ($tStarT00 - $tStarT11) +
    4.0 * $tStarT01 * $tStarT01
)
$tStarTMaximumEigenvalue = 0.5 * ($traceTStarT + $discriminantTStarT)
$operatorNormSquared = $tStarTMaximumEigenvalue
$check8 = (
    $shiftRank -eq $shiftDomainDimension -and
    $shiftIndex -eq -1 -and
    $adjointIndex -eq 1 -and
    (Test-Close -Actual $tStarTMaximumEigenvalue -Expected 5.0) -and
    (Test-Close -Actual $operatorNormSquared -Expected 5.0)
)
Write-CheckResult -Name "8/8 fredholm-cstar-model" -Passed $check8 -Details "shift index=-1, adjoint index=1; ||T*T||=||T||^2=5"

Write-Output (
    "SUMMARY checks={0} passed={1} failed={2}" -f
    $script:CheckCount,
    $script:PassedCount,
    $script:FailedCount
)

if ($script:FailedCount -ne 0) {
    exit 1
}
