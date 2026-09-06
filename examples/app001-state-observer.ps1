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

function Test-VectorClose {
    param(
        [Parameter(Mandatory = $true)]
        [double[]]$Actual,

        [Parameter(Mandatory = $true)]
        [double[]]$Expected,

        [double]$Tolerance = $script:Tolerance
    )

    if ($Actual.Length -ne $Expected.Length) {
        return $false
    }

    for ($index = 0; $index -lt $Actual.Length; $index++) {
        if (-not (Test-Close -Actual $Actual[$index] -Expected $Expected[$index] -Tolerance $Tolerance)) {
            return $false
        }
    }
    return $true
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

function Get-Determinant2 {
    param(
        [Parameter(Mandatory = $true)]
        [double[,]]$Matrix
    )

    return $Matrix[0, 0] * $Matrix[1, 1] - $Matrix[0, 1] * $Matrix[1, 0]
}

function Get-CharacteristicCoefficients2 {
    param(
        [Parameter(Mandatory = $true)]
        [double[,]]$Matrix
    )

    $trace = $Matrix[0, 0] + $Matrix[1, 1]
    $determinant = Get-Determinant2 -Matrix $Matrix
    return [double[]]@(1.0, -$trace, $determinant)
}

function Get-PolynomialProduct {
    param(
        [Parameter(Mandatory = $true)]
        [double[]]$Left,

        [Parameter(Mandatory = $true)]
        [double[]]$Right
    )

    $product = [double[]]::new($Left.Length + $Right.Length - 1)
    for ($leftIndex = 0; $leftIndex -lt $Left.Length; $leftIndex++) {
        for ($rightIndex = 0; $rightIndex -lt $Right.Length; $rightIndex++) {
            $product[$leftIndex + $rightIndex] += $Left[$leftIndex] * $Right[$rightIndex]
        }
    }
    return $product
}

# Plant: xdot=A*x+B*u, y=C*x. Only the first state is measured.
[double[,]]$a = [double[,]]::new(2, 2)
$a[0, 0] = 0.0
$a[0, 1] = 1.0
$a[1, 0] = 0.0
$a[1, 1] = 0.0
[double[]]$b = @(0.0, 1.0)
[double[]]$c = @(1.0, 0.0)

# 1. The controllability matrix [B AB] has full rank.
$ab = @(
    ($a[0, 0] * $b[0] + $a[0, 1] * $b[1]),
    ($a[1, 0] * $b[0] + $a[1, 1] * $b[1])
)
[double[,]]$controllability = [double[,]]::new(2, 2)
$controllability[0, 0] = $b[0]
$controllability[1, 0] = $b[1]
$controllability[0, 1] = $ab[0]
$controllability[1, 1] = $ab[1]
$controllabilityDeterminant = Get-Determinant2 -Matrix $controllability
$check1 = Test-Close -Actual $controllabilityDeterminant -Expected -1.0
Write-CheckResult -Name "1/8 controllability-rank" -Passed $check1 -Details "det[B AB]=-1, so the plant is controllable"

# 2. The observability matrix [C; CA] has full rank.
$ca = @(
    ($c[0] * $a[0, 0] + $c[1] * $a[1, 0]),
    ($c[0] * $a[0, 1] + $c[1] * $a[1, 1])
)
[double[,]]$observability = [double[,]]::new(2, 2)
$observability[0, 0] = $c[0]
$observability[0, 1] = $c[1]
$observability[1, 0] = $ca[0]
$observability[1, 1] = $ca[1]
$observabilityDeterminant = Get-Determinant2 -Matrix $observability
$check2 = Test-Close -Actual $observabilityDeterminant -Expected 1.0
Write-CheckResult -Name "2/8 observability-rank" -Passed $check2 -Details "det[C; CA]=1, so the two states are observable from y=x1"

# 3. K=(2,3) places the state-feedback poles at -1 and -2.
[double[]]$k = @(2.0, 3.0)
[double[,]]$stateFeedback = [double[,]]::new(2, 2)
for ($row = 0; $row -lt 2; $row++) {
    for ($column = 0; $column -lt 2; $column++) {
        $stateFeedback[$row, $column] = $a[$row, $column] - $b[$row] * $k[$column]
    }
}
$controllerPolynomial = Get-CharacteristicCoefficients2 -Matrix $stateFeedback
$check3 = (Test-VectorClose -Actual $controllerPolynomial -Expected @(1.0, 3.0, 2.0)) -and
    (Test-Close -Actual ((-1.0 * -1.0) + 3.0 * -1.0 + 2.0) -Expected 0.0) -and
    (Test-Close -Actual ((-2.0 * -2.0) + 3.0 * -2.0 + 2.0) -Expected 0.0)
Write-CheckResult -Name "3/8 controller-poles" -Passed $check3 -Details "K=(2,3) gives lambda^2+3 lambda+2 and poles -1,-2"

# 4. L=(7,12)^T places the observer-error poles at -3 and -4.
[double[]]$l = @(7.0, 12.0)
[double[,]]$observerError = [double[,]]::new(2, 2)
for ($row = 0; $row -lt 2; $row++) {
    for ($column = 0; $column -lt 2; $column++) {
        $observerError[$row, $column] = $a[$row, $column] - $l[$row] * $c[$column]
    }
}
$observerPolynomial = Get-CharacteristicCoefficients2 -Matrix $observerError
$check4 = (Test-VectorClose -Actual $observerPolynomial -Expected @(1.0, 7.0, 12.0)) -and
    (Test-Close -Actual ((-3.0 * -3.0) + 7.0 * -3.0 + 12.0) -Expected 0.0) -and
    (Test-Close -Actual ((-4.0 * -4.0) + 7.0 * -4.0 + 12.0) -Expected 0.0)
Write-CheckResult -Name "4/8 observer-poles" -Passed $check4 -Details "L=(7,12)^T gives lambda^2+7 lambda+12 and poles -3,-4"

# 5. In (x,e) coordinates, observer-based feedback is block upper triangular.
# Build [A-BK BK; 0 A-LC], inspect every block, and then use its block structure
# to check the product of the two characteristic polynomials.
[double[,]]$closedLoop = [double[,]]::new(4, 4)
for ($row = 0; $row -lt 2; $row++) {
    for ($column = 0; $column -lt 2; $column++) {
        $closedLoop[$row, $column] = $a[$row, $column] - $b[$row] * $k[$column]
        $closedLoop[$row, ($column + 2)] = $b[$row] * $k[$column]
        $closedLoop[($row + 2), $column] = 0.0
        $closedLoop[($row + 2), ($column + 2)] = $a[$row, $column] - $l[$row] * $c[$column]
    }
}

[double[,]]$expectedClosedLoop = [double[,]]::new(4, 4)
$expectedRows = @(
    @(0.0, 1.0, 0.0, 0.0),
    @(-2.0, -3.0, 2.0, 3.0),
    @(0.0, 0.0, -7.0, 1.0),
    @(0.0, 0.0, -12.0, 0.0)
)
for ($row = 0; $row -lt 4; $row++) {
    for ($column = 0; $column -lt 4; $column++) {
        $expectedClosedLoop[$row, $column] = $expectedRows[$row][$column]
    }
}

$closedLoopBlocksCorrect = $true
for ($row = 0; $row -lt 2; $row++) {
    for ($column = 0; $column -lt 2; $column++) {
        $closedLoopBlocksCorrect = $closedLoopBlocksCorrect -and
            (Test-Close -Actual $closedLoop[$row, $column] -Expected $stateFeedback[$row, $column]) -and
            (Test-Close -Actual $closedLoop[$row, ($column + 2)] -Expected ($b[$row] * $k[$column])) -and
            (Test-Close -Actual $closedLoop[($row + 2), $column] -Expected 0.0) -and
            (Test-Close -Actual $closedLoop[($row + 2), ($column + 2)] -Expected $observerError[$row, $column])
    }
}
for ($row = 0; $row -lt 4; $row++) {
    for ($column = 0; $column -lt 4; $column++) {
        $closedLoopBlocksCorrect = $closedLoopBlocksCorrect -and
            (Test-Close -Actual $closedLoop[$row, $column] -Expected $expectedClosedLoop[$row, $column])
    }
}
$separatedPolynomial = Get-PolynomialProduct -Left $controllerPolynomial -Right $observerPolynomial
$check5 = $closedLoopBlocksCorrect -and
    (Test-VectorClose -Actual $separatedPolynomial -Expected @(1.0, 10.0, 35.0, 50.0, 24.0))
Write-CheckResult -Name "5/8 separation-polynomial" -Passed $check5 -Details "[A-BK BK; 0 A-LC] has the four required blocks and characteristic polynomial lambda^4+10 lambda^3+35 lambda^2+50 lambda+24"

# 6. The vector (1,4)^T is an observer-error eigenvector for eigenvalue -3.
$errorMode = @(1.0, 4.0)
$errorModeDerivative = @(
    ($observerError[0, 0] * $errorMode[0] + $observerError[0, 1] * $errorMode[1]),
    ($observerError[1, 0] * $errorMode[0] + $observerError[1, 1] * $errorMode[1])
)
$check6 = Test-VectorClose -Actual $errorModeDerivative -Expected @(-3.0, -12.0)
Write-CheckResult -Name "6/8 nominal-error-decay" -Passed $check6 -Details "(A-LC)(1,4)^T=-3(1,4)^T, so this mode decays as exp(-3t)"

# 7. An unstable unobservable mode cannot be repaired by an observer gain.
# For A=diag(1,-1), C=(0,1), C*(1,0)^T=0. Hence L*C*(1,0)^T=0
# for every gain L, while A*(1,0)^T=(1,0)^T remains unstable.
[double[]]$arbitraryGain = @(2.0, 5.0)
[double[,]]$notDetectable = [double[,]]::new(2, 2)
$notDetectable[0, 0] = 1.0 - $arbitraryGain[0] * 0.0
$notDetectable[0, 1] = 0.0 - $arbitraryGain[0] * 1.0
$notDetectable[1, 0] = 0.0 - $arbitraryGain[1] * 0.0
$notDetectable[1, 1] = -1.0 - $arbitraryGain[1] * 1.0
$badPolynomial = Get-CharacteristicCoefficients2 -Matrix $notDetectable
$badAtOne = 1.0 + $badPolynomial[1] + $badPolynomial[2]
[double[]]$unseenDirection = @(1.0, 0.0)
[double[]]$notDetectableOutput = @(0.0, 1.0)
$unseenOutput = $notDetectableOutput[0] * $unseenDirection[0] +
    $notDetectableOutput[1] * $unseenDirection[1]
$gainCorrection = @(
    ($arbitraryGain[0] * $unseenOutput),
    ($arbitraryGain[1] * $unseenOutput)
)
$unchangedFirstColumn = @($notDetectable[0, 0], $notDetectable[1, 0])
$check7 = (Test-Close -Actual $unseenOutput -Expected 0.0) -and
    (Test-VectorClose -Actual $gainCorrection -Expected @(0.0, 0.0)) -and
    (Test-VectorClose -Actual $unchangedFirstColumn -Expected $unseenDirection) -and
    (Test-Close -Actual $badAtOne -Expected 0.0)
Write-CheckResult -Name "7/8 undetectable-unstable-mode" -Passed $check7 -Details "C*(1,0)^T=0 makes the correction L*C*(1,0)^T zero for every L, so the unstable eigenvalue 1 remains"

# 8. With plant disturbance w and measurement noise v,
# e=x-xhat obeys edot=(A-LC)e+w-Lv; the known input B*u cancels.
$state = @(2.0, -1.0)
$estimate = @(0.5, 1.5)
$control = 0.7
$disturbance = @(0.2, -0.3)
$measurementNoise = -0.4
$measurement = $c[0] * $state[0] + $c[1] * $state[1] + $measurementNoise
$outputResidual = $measurement - ($c[0] * $estimate[0] + $c[1] * $estimate[1])
$plantDerivative = @(
    ($a[0, 0] * $state[0] + $a[0, 1] * $state[1] + $b[0] * $control + $disturbance[0]),
    ($a[1, 0] * $state[0] + $a[1, 1] * $state[1] + $b[1] * $control + $disturbance[1])
)
$observerDerivative = @(
    ($a[0, 0] * $estimate[0] + $a[0, 1] * $estimate[1] + $b[0] * $control + $l[0] * $outputResidual),
    ($a[1, 0] * $estimate[0] + $a[1, 1] * $estimate[1] + $b[1] * $control + $l[1] * $outputResidual)
)
$actualErrorDerivative = @(
    ($plantDerivative[0] - $observerDerivative[0]),
    ($plantDerivative[1] - $observerDerivative[1])
)
$estimationError = @(($state[0] - $estimate[0]), ($state[1] - $estimate[1]))
$predictedErrorDerivative = @(
    ($observerError[0, 0] * $estimationError[0] + $observerError[0, 1] * $estimationError[1] + $disturbance[0] - $l[0] * $measurementNoise),
    ($observerError[1, 0] * $estimationError[0] + $observerError[1, 1] * $estimationError[1] + $disturbance[1] - $l[1] * $measurementNoise)
)
$check8 = (Test-VectorClose -Actual $actualErrorDerivative -Expected $predictedErrorDerivative) -and
    (Test-VectorClose -Actual $predictedErrorDerivative -Expected @(-10.0, -13.5))
Write-CheckResult -Name "8/8 disturbance-noise-signs" -Passed $check8 -Details "direct subtraction gives (A-LC)e+w-Lv=(-10,-13.5), with B*u cancelled"

Write-Output (
    "SUMMARY checks={0} passed={1} failed={2}" -f
    $script:CheckCount,
    $script:PassedCount,
    $script:FailedCount
)

if ($script:FailedCount -ne 0) {
    exit 1
}
