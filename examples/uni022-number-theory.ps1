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

function Get-GreatestCommonDivisor {
    param(
        [Parameter(Mandatory = $true)]
        [long]$Left,

        [Parameter(Mandatory = $true)]
        [long]$Right
    )

    $a = [Math]::Abs($Left)
    $b = [Math]::Abs($Right)
    while ($b -ne 0) {
        $remainder = $a % $b
        $a = $b
        $b = $remainder
    }
    return [long]$a
}

function Get-ExtendedGreatestCommonDivisor {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(1, [long]::MaxValue)]
        [long]$Left,

        [Parameter(Mandatory = $true)]
        [ValidateRange(1, [long]::MaxValue)]
        [long]$Right
    )

    $oldR = $Left
    $r = $Right
    $oldS = [long]1
    $s = [long]0
    $oldT = [long]0
    $t = [long]1
    while ($r -ne 0) {
        $quotient = [long][Math]::Floor($oldR / $r)

        $nextR = $oldR - $quotient * $r
        $oldR = $r
        $r = $nextR

        $nextS = $oldS - $quotient * $s
        $oldS = $s
        $s = $nextS

        $nextT = $oldT - $quotient * $t
        $oldT = $t
        $t = $nextT
    }

    return [pscustomobject]@{
        Gcd = [long]$oldR
        LeftCoefficient = [long]$oldS
        RightCoefficient = [long]$oldT
    }
}

function Get-PowerModulo {
    param(
        [Parameter(Mandatory = $true)]
        [long]$Base,

        [Parameter(Mandatory = $true)]
        [ValidateRange(0, [long]::MaxValue)]
        [long]$Exponent,

        [Parameter(Mandatory = $true)]
        [ValidateRange(2, [long]::MaxValue)]
        [long]$Modulus
    )

    $factor = (($Base % $Modulus) + $Modulus) % $Modulus
    $result = [long]1
    $power = $Exponent
    while ($power -gt 0) {
        if (($power % 2) -eq 1) {
            $result = ($result * $factor) % $Modulus
        }
        $factor = ($factor * $factor) % $Modulus
        $power = [long][Math]::Floor($power / 2)
    }
    return [long]$result
}

function Get-Divisors {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(1, 1000000)]
        [int]$Number
    )

    $values = New-Object System.Collections.Generic.List[int]
    for ($candidate = 1; $candidate -le $Number; $candidate++) {
        if (($Number % $candidate) -eq 0) {
            $values.Add($candidate)
        }
    }
    return ,$values.ToArray()
}

function Get-EulerPhi {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(1, 1000000)]
        [int]$Number
    )

    $count = 0
    for ($candidate = 1; $candidate -le $Number; $candidate++) {
        if ((Get-GreatestCommonDivisor -Left $candidate -Right $Number) -eq 1) {
            $count++
        }
    }
    return [int]$count
}

function Get-MobiusValue {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(1, 1000000)]
        [int]$Number
    )

    if ($Number -eq 1) {
        return [int]1
    }
    $remaining = $Number
    $distinctPrimes = 0
    for ($prime = 2; $prime * $prime -le $remaining; $prime++) {
        if (($remaining % $prime) -ne 0) {
            continue
        }
        $exponent = 0
        while (($remaining % $prime) -eq 0) {
            $remaining = [int]($remaining / $prime)
            $exponent++
        }
        if ($exponent -gt 1) {
            return [int]0
        }
        $distinctPrimes++
    }
    if ($remaining -gt 1) {
        $distinctPrimes++
    }
    if (($distinctPrimes % 2) -eq 0) {
        return [int]1
    }
    return [int]-1
}

function Get-PAdicValuation {
    param(
        [Parameter(Mandatory = $true)]
        [long]$Number,

        [Parameter(Mandatory = $true)]
        [ValidateRange(2, 1000000)]
        [int]$Prime
    )

    if ($Number -eq 0) {
        throw "The valuation of zero is represented symbolically, not by a finite integer."
    }
    $remaining = [Math]::Abs($Number)
    $valuation = 0
    while (($remaining % $Prime) -eq 0) {
        $remaining = [long]($remaining / $Prime)
        $valuation++
    }
    return [int]$valuation
}

function Test-Prime {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(0, 1000000)]
        [int]$Number
    )

    if ($Number -lt 2) {
        return $false
    }
    if ($Number -eq 2) {
        return $true
    }
    if (($Number % 2) -eq 0) {
        return $false
    }
    for ($candidate = 3; $candidate * $candidate -le $Number; $candidate += 2) {
        if (($Number % $candidate) -eq 0) {
            return $false
        }
    }
    return $true
}

Write-Output "NOTICE finite-model-only: these deterministic checks verify fixed identities and bounded enumerations; they do not prove general factorization, class-group, analytic-continuation, prime-distribution, or Diophantine theorems"

# 1. Euclid's algorithm and a Bezout certificate agree.
$extended = Get-ExtendedGreatestCommonDivisor -Left 252 -Right 198
$check1 = (
    $extended.Gcd -eq 18 -and
    252 * $extended.LeftCoefficient + 198 * $extended.RightCoefficient -eq 18 -and
    $extended.LeftCoefficient -eq 4 -and
    $extended.RightCoefficient -eq -5
)
Write-CheckResult -Name "1/12 euclid-bezout" -Passed $check1 -Details "gcd(252,198)=18 with the certificate 4*252-5*198=18"

# 2. The linear Diophantine parameterization satisfies the equation and its congruence class.
$diophantineValid = $true
for ($parameter = -25; $parameter -le 25; $parameter++) {
    $x = -1 + 7 * $parameter
    $y = 1 - 5 * $parameter
    if (15 * $x + 21 * $y -ne 6) {
        $diophantineValid = $false
    }
}
$check2 = $diophantineValid -and ((Get-GreatestCommonDivisor -Left 15 -Right 21) -eq 3) -and ((5 % 3) -ne 0)
Write-CheckResult -Name "2/12 linear-diophantine" -Passed $check2 -Details "51 parameter values solve 15x+21y=6, while gcd 3 obstructs right-hand side 5"

# 3. Pairwise-coprime and generalized CRT examples are both checked by substitution.
$crtCoprime = New-Object System.Collections.Generic.List[int]
for ($candidate = 0; $candidate -lt 105; $candidate++) {
    if (($candidate % 3) -eq 2 -and ($candidate % 5) -eq 3 -and ($candidate % 7) -eq 2) {
        $crtCoprime.Add($candidate)
    }
}
$crtGeneral = New-Object System.Collections.Generic.List[int]
for ($candidate = 0; $candidate -lt 12; $candidate++) {
    if (($candidate % 4) -eq 1 -and ($candidate % 6) -eq 3) {
        $crtGeneral.Add($candidate)
    }
}
$check3 = (
    $crtCoprime.Count -eq 1 -and $crtCoprime[0] -eq 23 -and
    $crtGeneral.Count -eq 1 -and $crtGeneral[0] -eq 9 -and
    ((17 * 38) % 43) -eq 1
)
Write-CheckResult -Name "3/12 chinese-remainders" -Passed $check3 -Details "the representatives are 23 mod 105 and 9 mod 12, while 38 is the inverse of 17 mod 43"

# 4. Units, zero divisors, and the four roots of x^2=1 modulo 8 are enumerated.
$unitsModuloEight = New-Object System.Collections.Generic.List[int]
$rootsModuloEight = New-Object System.Collections.Generic.List[int]
for ($candidate = 0; $candidate -lt 8; $candidate++) {
    if ((Get-GreatestCommonDivisor -Left $candidate -Right 8) -eq 1) {
        $unitsModuloEight.Add($candidate)
    }
    if ((($candidate * $candidate - 1) % 8) -eq 0) {
        $rootsModuloEight.Add($candidate)
    }
}
$check4 = (
    ($unitsModuloEight -join ",") -eq "1,3,5,7" -and
    ($rootsModuloEight -join ",") -eq "1,3,5,7" -and
    ((2 * 4) % 8) -eq 0
)
Write-CheckResult -Name "4/12 quotient-ring-boundary" -Passed $check4 -Details "modulo 8 the four units are also four roots of x^2=1, and 2*4=0"

# 5. Euler phi and Mobius divisor identities hold over a fixed bounded range.
$arithmeticFunctionsValid = $true
for ($number = 1; $number -le 200; $number++) {
    $phiSum = 0
    $mobiusSum = 0
    foreach ($divisor in (Get-Divisors -Number $number)) {
        $phiSum += Get-EulerPhi -Number $divisor
        $mobiusSum += Get-MobiusValue -Number $divisor
    }
    $expectedMobius = 0
    if ($number -eq 1) {
        $expectedMobius = 1
    }
    if ($phiSum -ne $number -or $mobiusSum -ne $expectedMobius) {
        $arithmeticFunctionsValid = $false
    }
}
Write-CheckResult -Name "5/12 phi-mobius-convolution" -Passed $arithmeticFunctionsValid -Details "sum_{d|n} phi(d)=n and sum_{d|n} mu(d)=epsilon(n) for 1<=n<=200"

# 6. The Korselt conditions and all coprime Fermat congruences are checked for 561.
$carmichaelValid = ((561 % 3) -eq 0) -and ((561 % 11) -eq 0) -and ((561 % 17) -eq 0)
foreach ($prime in [int[]]@(3, 11, 17)) {
    if ((560 % ($prime - 1)) -ne 0) {
        $carmichaelValid = $false
    }
}
for ($base = 1; $base -lt 561; $base++) {
    if ((Get-GreatestCommonDivisor -Left $base -Right 561) -eq 1) {
        if ((Get-PowerModulo -Base $base -Exponent 560 -Modulus 561) -ne 1) {
            $carmichaelValid = $false
        }
    }
}
Write-CheckResult -Name "6/12 carmichael-561" -Passed $carmichaelValid -Details "561=3*11*17 satisfies Korselt and a^560=1 for every enumerated coprime residue"

# 7. Quadratic residues modulo 7 and their nonsingular lifts modulo 49 are exact.
$residuesModuloSeven = New-Object System.Collections.Generic.HashSet[int]
for ($candidate = 1; $candidate -lt 7; $candidate++) {
    [void]$residuesModuloSeven.Add(($candidate * $candidate) % 7)
}
$rootsModuloFortyNine = New-Object System.Collections.Generic.List[int]
for ($candidate = 0; $candidate -lt 49; $candidate++) {
    if ((($candidate * $candidate - 2) % 49) -eq 0) {
        $rootsModuloFortyNine.Add($candidate)
    }
}
$check7 = (
    (($residuesModuloSeven | Sort-Object) -join ",") -eq "1,2,4" -and
    ($rootsModuloFortyNine -join ",") -eq "10,39" -and
    ((2 * 3) % 7) -ne 0 -and ((2 * 4) % 7) -ne 0
)
Write-CheckResult -Name "7/12 quadratic-residue-lift" -Passed $check7 -Details "the nonzero squares mod 7 are 1,2,4 and x^2=2 has the two lifts 10,39 mod 49"

# 8. Euclidean quotients reconstruct 415/93 and sqrt(2) convergents alternate Pell signs.
$numerator = 415
$denominator = 93
$quotients = New-Object System.Collections.Generic.List[int]
while ($denominator -ne 0) {
    $quotient = [int][Math]::Floor($numerator / $denominator)
    $quotients.Add($quotient)
    $remainder = $numerator % $denominator
    $numerator = $denominator
    $denominator = $remainder
}
$pellNumerators = [int[]]@(1, 3, 7, 17)
$pellDenominators = [int[]]@(1, 2, 5, 12)
$pellSigns = [int[]]@(-1, 1, -1, 1)
$pellValid = $true
for ($index = 0; $index -lt $pellNumerators.Count; $index++) {
    if ($pellNumerators[$index] * $pellNumerators[$index] - 2 * $pellDenominators[$index] * $pellDenominators[$index] -ne $pellSigns[$index]) {
        $pellValid = $false
    }
}
$check8 = (($quotients.ToArray() -join ",") -eq "4,2,6,7") -and $pellValid
Write-CheckResult -Name "8/12 continued-fractions-pell" -Passed $check8 -Details "415/93 has quotients 4,2,6,7 and four sqrt(2) convergents alternate Pell signs"

# 9. Norms expose the two nonassociate factorizations of 6 in Z[sqrt(-5)].
$normTwoOrThreeExists = $false
for ($a = -10; $a -le 10; $a++) {
    for ($b = -10; $b -le 10; $b++) {
        $norm = $a * $a + 5 * $b * $b
        if ($norm -eq 2 -or $norm -eq 3) {
            $normTwoOrThreeExists = $true
        }
    }
}
$check9 = (
    -not $normTwoOrThreeExists -and
    (2 * 3) -eq 6 -and
    (1 * 1 + 5 * 1 * 1) -eq 6 -and
    (4 * 9) -eq (6 * 6)
)
Write-CheckResult -Name "9/12 quadratic-integer-norm" -Passed $check9 -Details "no element in the exhaustive norm range has norm 2 or 3, while both factorizations have norm 36"

# 10. A fixed rational verifies p-adic exponents, the ultrametric inequality, and the product formula.
$numerator = 756
$denominator = 1250
$productFormula = [Math]::Abs($numerator / [double]$denominator)
foreach ($prime in [int[]]@(2, 3, 5, 7)) {
    $valuation = (Get-PAdicValuation -Number $numerator -Prime $prime) - (Get-PAdicValuation -Number $denominator -Prime $prime)
    $productFormula *= [Math]::Pow($prime, -$valuation)
}
$valuationX = Get-PAdicValuation -Number 75 -Prime 5
$valuationY = Get-PAdicValuation -Number 50 -Prime 5
$valuationSum = Get-PAdicValuation -Number 125 -Prime 5
$check10 = (
    [Math]::Abs($productFormula - 1.0) -lt 1.0e-12 -and
    $valuationX -eq 2 -and $valuationY -eq 2 -and $valuationSum -eq 3 -and
    $valuationSum -ge [Math]::Min($valuationX, $valuationY)
)
Write-CheckResult -Name "10/12 valuations-product-formula" -Passed $check10 -Details "756/1250 satisfies the normalized product formula and v5(75+50)=3 exceeds min(2,2)"

# 11. The conditionally convergent character series for chi_4 approaches pi/4 in a fixed truncation.
$characterTerms = 250000
$characterSum = 0.0
for ($index = 0; $index -lt $characterTerms; $index++) {
    $sign = 1.0
    if (($index % 2) -eq 1) {
        $sign = -1.0
    }
    $characterSum += $sign / (2.0 * $index + 1.0)
}
$check11 = [Math]::Abs($characterSum - [Math]::PI / 4.0) -lt 2.1e-6
Write-CheckResult -Name "11/12 dirichlet-character-series" -Passed $check11 -Details "250000 terms of L(1,chi_4) lie within the alternating-series bound of pi/4"

# 12. Fixed prime counts and residue-class counts provide bounded regression data only.
$primeCount100 = 0
$primeCount1000 = 0
$oneModuloFour = 0
$threeModuloFour = 0
for ($number = 2; $number -le 1000; $number++) {
    if (Test-Prime -Number $number) {
        $primeCount1000++
        if ($number -le 100) {
            $primeCount100++
        }
        if (($number % 4) -eq 1) {
            $oneModuloFour++
        }
        elseif (($number % 4) -eq 3) {
            $threeModuloFour++
        }
    }
}
$check12 = (
    $primeCount100 -eq 25 -and
    $primeCount1000 -eq 168 -and
    $oneModuloFour -eq 80 -and
    $threeModuloFour -eq 87
)
Write-CheckResult -Name "12/12 bounded-prime-table" -Passed $check12 -Details "pi(100)=25, pi(1000)=168, with 80 and 87 odd primes in the two reduced classes mod 4"

Write-Output (
    "SUMMARY checks={0} passed={1} failed={2}" -f
    $script:CheckCount,
    $script:PassedCount,
    $script:FailedCount
)

if ($script:FailedCount -ne 0) {
    exit 1
}
