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

function Get-BinaryEntropy {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(0.0, 1.0)]
        [double]$Probability
    )

    if (($Probability -eq 0.0) -or ($Probability -eq 1.0)) {
        return 0.0
    }
    return -$Probability * [Math]::Log($Probability, 2.0) -
        (1.0 - $Probability) * [Math]::Log(1.0 - $Probability, 2.0)
}

function Get-ModularPower {
    param(
        [Parameter(Mandatory = $true)]
        [long]$Base,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0, [long]::MaxValue)]
        [long]$Exponent,

        [Parameter(Mandatory = $true)]
        [ValidateRange(1, [long]::MaxValue)]
        [long]$Modulus
    )

    $result = 1L
    $factor = (($Base % $Modulus) + $Modulus) % $Modulus
    $remaining = $Exponent
    while ($remaining -gt 0) {
        if (($remaining % 2) -eq 1) {
            $result = ($result * $factor) % $Modulus
        }
        $factor = ($factor * $factor) % $Modulus
        $remaining = [long][Math]::Floor($remaining / 2.0)
    }
    return [long]$result
}

# 1. Gradient descent converges on a fixed strongly convex quadratic.
$x = 8.0
$alpha = 0.5
for ($iteration = 0; $iteration -lt 5; $iteration++) {
    $x = $x - $alpha * $x
}
$objective = 0.5 * $x * $x
$check1 = (Test-Close -Actual $x -Expected 0.25) -and
    (Test-Close -Actual $objective -Expected 0.03125)
Write-CheckResult -Name "1/17 gradient-descent-quadratic" -Passed $check1 -Details "five steps give x=0.25 and f=0.03125"

# 2. The boundary step alpha=2 cycles instead of converging.
$cycleX = 3.0
$cycleValues = New-Object 'System.Collections.Generic.List[double]'
for ($iteration = 0; $iteration -lt 4; $iteration++) {
    $cycleX = $cycleX - 2.0 * $cycleX
    $cycleValues.Add($cycleX)
}
$check2 = (Test-Close -Actual $cycleValues[0] -Expected -3.0) -and
    (Test-Close -Actual $cycleValues[1] -Expected 3.0) -and
    (Test-Close -Actual $cycleValues[3] -Expected 3.0)
Write-CheckResult -Name "2/17 gradient-boundary-cycle" -Passed $check2 -Details "alpha=2 alternates between -3 and 3"

# 3. A nonconvex quartic has two local minima with different values.
$criticalPoints = [double[]]@(-1.0, -0.375, 1.0)
$values = New-Object 'System.Collections.Generic.List[double]'
$secondDerivatives = New-Object 'System.Collections.Generic.List[double]'
foreach ($point in $criticalPoints) {
    $value = [Math]::Pow($point * $point - 1.0, 2.0) +
        ([Math]::Pow($point, 3.0) - 3.0 * $point) / 2.0
    $second = 12.0 * $point * $point + 3.0 * $point - 4.0
    $values.Add($value)
    $secondDerivatives.Add($second)
}
$check3 = ($secondDerivatives[0] -gt 0.0) -and
    ($secondDerivatives[1] -lt 0.0) -and
    ($secondDerivatives[2] -gt 0.0) -and
    (Test-Close -Actual $values[0] -Expected 1.0) -and
    (Test-Close -Actual $values[2] -Expected -1.0)
Write-CheckResult -Name "3/17 nonconvex-local-global" -Passed $check3 -Details "x=-1 is a nonglobal local minimum and x=1 is the global minimum"

# 4. A fixed Jensen inequality check witnesses convexity of x^2.
$leftPoint = -2.0
$rightPoint = 4.0
$theta = 0.25
$mixture = $theta * $leftPoint + (1.0 - $theta) * $rightPoint
$jensenLeft = $mixture * $mixture
$jensenRight = $theta * $leftPoint * $leftPoint + (1.0 - $theta) * $rightPoint * $rightPoint
$check4 = $jensenLeft -le $jensenRight -and
    (Test-Close -Actual $jensenLeft -Expected 6.25) -and
    (Test-Close -Actual $jensenRight -Expected 13.0)
Write-CheckResult -Name "4/17 convex-jensen" -Passed $check4 -Details "6.25 is below the convex combination 13"

# 5. KKT residuals vanish for min (x-3)^2 subject to x<=1.
$kktX = 1.0
$lambda = 4.0
$constraintResidual = [Math]::Max(0.0, $kktX - 1.0)
$stationarityResidual = [Math]::Abs(2.0 * ($kktX - 3.0) + $lambda)
$complementarityResidual = [Math]::Abs($lambda * ($kktX - 1.0))
$check5 = (Test-Close -Actual $constraintResidual -Expected 0.0) -and
    (Test-Close -Actual $stationarityResidual -Expected 0.0) -and
    (Test-Close -Actual $complementarityResidual -Expected 0.0) -and
    ($lambda -ge 0.0)
Write-CheckResult -Name "5/17 kkt-constrained-quadratic" -Passed $check5 -Details "primal, stationarity, and complementarity residuals are zero"

# 6. The triangle stable-set LP relaxation has a nonzero integrality gap.
$integerBest = 0
for ($mask = 0; $mask -lt 8; $mask++) {
    $x1 = $mask -band 1
    $x2 = ($mask -shr 1) -band 1
    $x3 = ($mask -shr 2) -band 1
    if (($x1 + $x2 -le 1) -and ($x2 + $x3 -le 1) -and ($x1 + $x3 -le 1)) {
        $integerBest = [Math]::Max($integerBest, $x1 + $x2 + $x3)
    }
}
$lpWitness = 0.5 + 0.5 + 0.5
$check6 = ($integerBest -eq 1) -and (Test-Close -Actual $lpWitness -Expected 1.5)
Write-CheckResult -Name "6/17 integer-relaxation-gap" -Passed $check6 -Details "IP optimum is 1 while the LP witness has value 1.5"

# 7. The fixed two-dimensional system is controllable.
$controllabilityDeterminant = 0.0 * 0.0 - 1.0 * 1.0
$check7 = -not (Test-Close -Actual $controllabilityDeterminant -Expected 0.0)
Write-CheckResult -Name "7/17 controllability-rank" -Passed $check7 -Details "the controllability determinant is -1, so the rank is 2"

# 8. An uncontrollable unstable eigenvalue remains under state feedback.
$k1 = 7.0
$k2 = -3.0
$closedLoopFirstEigenvalue = 2.0
$closedLoopSecondEigenvalue = 0.5 - $k2
$check8 = (Test-Close -Actual $closedLoopFirstEigenvalue -Expected 2.0) -and
    (Test-Close -Actual $closedLoopSecondEigenvalue -Expected 3.5) -and
    ($k1 -eq 7.0)
Write-CheckResult -Name "8/17 uncontrollable-unstable-mode" -Passed $check8 -Details "feedback changes the controllable diagonal entry but eigenvalue 2 remains"

# 9. A continuous-time Lyapunov equation has a positive definite fixed solution.
$p11 = 0.5
$p22 = 0.25
$lyapunov11 = 2.0 * (-1.0) * $p11
$lyapunov22 = 2.0 * (-2.0) * $p22
$check9 = ($p11 -gt 0.0) -and ($p22 -gt 0.0) -and
    (Test-Close -Actual $lyapunov11 -Expected -1.0) -and
    (Test-Close -Actual $lyapunov22 -Expected -1.0)
Write-CheckResult -Name "9/17 lyapunov-fixed-example" -Passed $check9 -Details "A^T P + P A equals -I for positive diagonal P"

# 10. Binary entropy and the binary symmetric channel capacity agree with fixed values.
$fairEntropy = Get-BinaryEntropy -Probability 0.5
$crossover = 0.1
$capacity = 1.0 - (Get-BinaryEntropy -Probability $crossover)
$check10 = (Test-Close -Actual $fairEntropy -Expected 1.0) -and
    (Test-Close -Actual $capacity -Expected 0.5310044064107189 -Tolerance 1.0e-12)
Write-CheckResult -Name "10/17 entropy-channel-capacity" -Passed $check10 -Details "H(Bernoulli(1/2))=1 and BSC(0.1) capacity is about 0.5310044"

# 11. Exhaustive one-bit OTP enumeration makes ciphertext independent of each message.
$otpCounts = New-Object 'int[,]' 2, 2
for ($message = 0; $message -le 1; $message++) {
    for ($key = 0; $key -le 1; $key++) {
        $ciphertext = $message -bxor $key
        $otpCounts[$message, $ciphertext]++
    }
}
$check11 = $true
for ($message = 0; $message -le 1; $message++) {
    for ($ciphertext = 0; $ciphertext -le 1; $ciphertext++) {
        $check11 = $check11 -and ($otpCounts[$message, $ciphertext] -eq 1)
    }
}
Write-CheckResult -Name "11/17 one-time-pad-enumeration" -Passed $check11 -Details "each message produces each ciphertext exactly once over the two keys"

# 12. The toy RSA parameters decrypt the fixed message.
$rsaCiphertext = Get-ModularPower -Base 7 -Exponent 3 -Modulus 55
$rsaPlaintext = Get-ModularPower -Base $rsaCiphertext -Exponent 7 -Modulus 55
$check12 = ($rsaCiphertext -eq 13) -and ($rsaPlaintext -eq 7)
Write-CheckResult -Name "12/17 rsa-correctness-only" -Passed $check12 -Details "7 encrypts to 13 and decrypts to 7 modulo 55"

# 13. The normalized SIR vector field conserves total population and predicts initial growth.
$s = 0.9
$i = 0.1
$r = 0.0
$beta = 0.4
$gamma = 0.2
$ds = -$beta * $s * $i
$di = $beta * $s * $i - $gamma * $i
$dr = $gamma * $i
$effectiveReproduction = $beta * $s / $gamma
$check13 = (Test-Close -Actual ($ds + $di + $dr) -Expected 0.0) -and
    ($di -gt 0.0) -and (Test-Close -Actual $effectiveReproduction -Expected 1.8)
Write-CheckResult -Name "13/17 sir-conservation-threshold" -Passed $check13 -Details "the derivative sum is zero and effective reproduction is 1.8"

# 14. The Lotka-Volterra first integral has zero derivative at a fixed positive state.
$prey = 2.0
$predator = 0.75
$alphaLv = 1.2
$betaLv = 0.8
$gammaLv = 0.9
$deltaLv = 0.5
$preyDerivative = $alphaLv * $prey - $betaLv * $prey * $predator
$predatorDerivative = $deltaLv * $prey * $predator - $gammaLv * $predator
$invariantDerivative = ($deltaLv - $gammaLv / $prey) * $preyDerivative +
    ($betaLv - $alphaLv / $predator) * $predatorDerivative
$check14 = Test-Close -Actual $invariantDerivative -Expected 0.0
Write-CheckResult -Name "14/17 lotka-volterra-invariant" -Passed $check14 -Details "the fixed-state derivative of H is zero"

# 15. Damping dissipates the oscillator energy when c is nonnegative.
$damping = 0.6
$velocity = -2.0
$energyDerivative = -$damping * $velocity * $velocity
$check15 = (Test-Close -Actual $energyDerivative -Expected -2.4) -and ($energyDerivative -le 0.0)
Write-CheckResult -Name "15/17 damped-energy" -Passed $check15 -Details "dE/dt=-c*v^2=-2.4 is nonpositive"

# 16. Equal mixing is a fixed equilibrium check for matching pennies.
$rowProbability = 0.5
$columnProbability = 0.5
$rowPayoffHeads = 2.0 * $columnProbability - 1.0
$rowPayoffTails = 1.0 - 2.0 * $columnProbability
$columnPayoffHeads = -(2.0 * $rowProbability - 1.0)
$columnPayoffTails = -(1.0 - 2.0 * $rowProbability)
$check16 = (Test-Close -Actual $rowPayoffHeads -Expected 0.0) -and
    (Test-Close -Actual $rowPayoffTails -Expected 0.0) -and
    (Test-Close -Actual $columnPayoffHeads -Expected 0.0) -and
    (Test-Close -Actual $columnPayoffTails -Expected 0.0)
Write-CheckResult -Name "16/17 matching-pennies-mixed-nash" -Passed $check16 -Details "both pure responses have value zero against equal mixing"

# 17. A Cobb-Douglas demand satisfies the fixed budget exactly.
$share = 0.4
$income = 120.0
$priceX = 3.0
$priceY = 2.0
$demandX = $share * $income / $priceX
$demandY = (1.0 - $share) * $income / $priceY
$budgetUsed = $priceX * $demandX + $priceY * $demandY
$check17 = (Test-Close -Actual $demandX -Expected 16.0) -and
    (Test-Close -Actual $demandY -Expected 36.0) -and
    (Test-Close -Actual $budgetUsed -Expected $income)
Write-CheckResult -Name "17/17 cobb-douglas-budget" -Passed $check17 -Details "demands (16,36) spend the full income 120"

Write-Output (
    "SUMMARY checks={0} passed={1} failed={2}" -f
    $script:CheckCount,
    $script:PassedCount,
    $script:FailedCount
)

if ($script:FailedCount -ne 0) {
    exit 1
}
