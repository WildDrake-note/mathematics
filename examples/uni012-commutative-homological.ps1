[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# These exhaustive checks concern only the fixed finite inputs named below.
# Successful output is a reproducibility check, not a proof of a general theorem.

function Assert-Equal {
    param(
        [object]$Actual,
        [object]$Expected,
        [string]$Label
    )

    if ($Actual -ne $Expected) {
        throw (
            '{0}: expected {1}, actual {2}' -f
            $Label,
            $Expected,
            $Actual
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

function Get-GreatestCommonDivisor {
    param(
        [int]$Left,
        [int]$Right
    )

    $a = [Math]::Abs($Left)
    $b = [Math]::Abs($Right)
    while ($b -ne 0) {
        $remainder = $a % $b
        $a = $b
        $b = $remainder
    }
    return $a
}

function Get-Mod {
    param(
        [int]$Value,
        [int]$Modulus
    )

    $remainder = $Value % $Modulus
    if ($remainder -lt 0) {
        $remainder += $Modulus
    }
    return $remainder
}

function Get-IdealElementsZn {
    param(
        [int]$Modulus,
        [int]$Generator
    )

    $elements = @{}
    for ($multiplier = 0; $multiplier -lt $Modulus; $multiplier++) {
        $value = Get-Mod `
            -Value ($Generator * $multiplier) `
            -Modulus $Modulus
        $elements[$value] = $true
    }
    return [int[]]@(
        $elements.Keys |
            ForEach-Object { [int]$_ } |
            Sort-Object
    )
}

function Test-ZModIntegralDomain {
    param([int]$Modulus)

    if ($Modulus -le 1) {
        return $false
    }
    for ($left = 1; $left -lt $Modulus; $left++) {
        for ($right = 1; $right -lt $Modulus; $right++) {
            if (
                (Get-Mod `
                    -Value ($left * $right) `
                    -Modulus $Modulus) -eq 0
            ) {
                return $false
            }
        }
    }
    return $true
}

function Test-ZModField {
    param([int]$Modulus)

    if ($Modulus -le 1) {
        return $false
    }
    for ($element = 1; $element -lt $Modulus; $element++) {
        $hasInverse = $false
        for ($candidate = 1; $candidate -lt $Modulus; $candidate++) {
            if (
                (Get-Mod `
                    -Value ($element * $candidate) `
                    -Modulus $Modulus) -eq 1
            ) {
                $hasInverse = $true
                break
            }
        }
        if (-not $hasInverse) {
            return $false
        }
    }
    return $true
}

function Normalize-ZAtPrimeFraction {
    param(
        [int]$Numerator,
        [int]$Denominator,
        [int]$Prime
    )

    if ($Denominator -eq 0) {
        throw 'A localization fraction cannot have denominator zero.'
    }
    if (
        (Get-GreatestCommonDivisor `
            -Left $Denominator `
            -Right $Prime) -ne 1
    ) {
        throw (
            'The denominator {0} is not allowed in Z_({1}).' -f
            $Denominator,
            $Prime
        )
    }
    if ($Numerator -eq 0) {
        return [pscustomobject]@{
            Numerator = 0
            Denominator = 1
        }
    }

    $gcd = Get-GreatestCommonDivisor `
        -Left $Numerator `
        -Right $Denominator
    $reducedNumerator = [int]($Numerator / $gcd)
    $reducedDenominator = [int]($Denominator / $gcd)
    if ($reducedDenominator -lt 0) {
        $reducedNumerator = -$reducedNumerator
        $reducedDenominator = -$reducedDenominator
    }
    return [pscustomobject]@{
        Numerator = $reducedNumerator
        Denominator = $reducedDenominator
    }
}

function Get-FractionText {
    param([pscustomobject]$Fraction)

    return ('{0}/{1}' -f $Fraction.Numerator, $Fraction.Denominator)
}

function Test-ZAtPrimeUnit {
    param(
        [pscustomobject]$Fraction,
        [int]$Prime
    )

    return (
        (Get-Mod `
            -Value $Fraction.Numerator `
            -Modulus $Prime) -ne 0
    )
}

function Add-TruncatedPolynomialF2 {
    param(
        [int]$Left,
        [int]$Right
    )

    return (($Left -bxor $Right) -band 7)
}

function Multiply-TruncatedPolynomialF2 {
    param(
        [int]$Left,
        [int]$Right
    )

    # Bit i is the coefficient of x^i; terms of degree at least 3 vanish.
    $result = 0
    for ($leftDegree = 0; $leftDegree -lt 3; $leftDegree++) {
        if (($Left -band (1 -shl $leftDegree)) -eq 0) {
            continue
        }
        for ($rightDegree = 0; $rightDegree -lt 3; $rightDegree++) {
            if (($Right -band (1 -shl $rightDegree)) -eq 0) {
                continue
            }
            $degree = $leftDegree + $rightDegree
            if ($degree -lt 3) {
                $result = $result -bxor (1 -shl $degree)
            }
        }
    }
    return ($result -band 7)
}

function Test-TruncatedPolynomialUnit {
    param([int]$Element)

    for ($candidate = 0; $candidate -lt 8; $candidate++) {
        if (
            (Multiply-TruncatedPolynomialF2 `
                -Left $Element `
                -Right $candidate) -eq 1
        ) {
            return $true
        }
    }
    return $false
}

function Test-TruncatedPolynomialNilpotent {
    param([int]$Element)

    $power = $Element
    for ($exponent = 1; $exponent -le 8; $exponent++) {
        if ($power -eq 0) {
            return $true
        }
        $power = Multiply-TruncatedPolynomialF2 `
            -Left $power `
            -Right $Element
    }
    return $false
}

function Test-TruncatedPolynomialIdeal {
    param([int]$Mask)

    if (($Mask -band 1) -eq 0) {
        return $false
    }
    for ($left = 0; $left -lt 8; $left++) {
        if (($Mask -band (1 -shl $left)) -eq 0) {
            continue
        }
        for ($right = 0; $right -lt 8; $right++) {
            if (($Mask -band (1 -shl $right)) -ne 0) {
                $sum = Add-TruncatedPolynomialF2 `
                    -Left $left `
                    -Right $right
                if (($Mask -band (1 -shl $sum)) -eq 0) {
                    return $false
                }
            }
            $product = Multiply-TruncatedPolynomialF2 `
                -Left $left `
                -Right $right
            if (($Mask -band (1 -shl $product)) -eq 0) {
                return $false
            }
        }
    }
    return $true
}

function Get-BitCount {
    param([int]$Mask)

    $count = 0
    for ($bit = 0; $bit -lt 8; $bit++) {
        if (($Mask -band (1 -shl $bit)) -ne 0) {
            $count++
        }
    }
    return $count
}

$totalChecks = 5
$passedChecks = 0

try {
    $modulus = 12
    $idealByElements = @{}
    for ($generator = 0; $generator -lt $modulus; $generator++) {
        $elements = Get-IdealElementsZn `
            -Modulus $modulus `
            -Generator $generator
        $key = $elements -join ','
        if (-not $idealByElements.ContainsKey($key)) {
            $canonicalGenerator = Get-GreatestCommonDivisor `
                -Left $modulus `
                -Right $generator
            $idealByElements[$key] = [pscustomobject]@{
                CanonicalGenerator = $canonicalGenerator
                Elements = $elements
            }
        }
    }
    $ideals = [object[]]@(
        $idealByElements.Values |
            Sort-Object CanonicalGenerator
    )
    Assert-Equal `
        -Actual $ideals.Count `
        -Expected 6 `
        -Label 'number of ideals of Z/12'
    Assert-Equal `
        -Actual (
            (
                $ideals |
                    ForEach-Object { $_.CanonicalGenerator }
            ) -join ','
        ) `
        -Expected '1,2,3,4,6,12' `
        -Label 'canonical ideal generators in Z/12'

    $primeIdealGenerators = @()
    $maximalIdealGenerators = @()
    foreach ($ideal in $ideals) {
        $quotientModulus = [int]$ideal.CanonicalGenerator
        Assert-Equal `
            -Actual @($ideal.Elements).Count `
            -Expected ([int]($modulus / $quotientModulus)) `
            -Label (
                'size of the ideal generated by {0} in Z/12' -f
                $quotientModulus
            )
        if (Test-ZModIntegralDomain -Modulus $quotientModulus) {
            $primeIdealGenerators += $quotientModulus
        }
        if (Test-ZModField -Modulus $quotientModulus) {
            $maximalIdealGenerators += $quotientModulus
        }
    }
    Assert-Equal `
        -Actual ($primeIdealGenerators -join ',') `
        -Expected '2,3' `
        -Label 'prime ideals of Z/12'
    Assert-Equal `
        -Actual ($maximalIdealGenerators -join ',') `
        -Expected '2,3' `
        -Label 'maximal ideals of Z/12'

    Write-Output (
        'CHECK z12_ideals: PASS scope=fixed_finite_ring ideals={0} canonical_generators={1} prime_generators={2} maximal_generators={3}' -f
        $ideals.Count,
        (
            (
                $ideals |
                    ForEach-Object { $_.CanonicalGenerator }
            ) -join ','
        ),
        ($primeIdealGenerators -join ','),
        ($maximalIdealGenerators -join ',')
    )
    $passedChecks++

    $localPrime = 5
    $localizationSamples = [object[]]@(
        [pscustomobject]@{
            Numerator = 6
            Denominator = 14
            Expected = '3/7'
            IsUnit = $true
        },
        [pscustomobject]@{
            Numerator = 10
            Denominator = 21
            Expected = '10/21'
            IsUnit = $false
        },
        [pscustomobject]@{
            Numerator = -6
            Denominator = 7
            Expected = '-6/7'
            IsUnit = $true
        },
        [pscustomobject]@{
            Numerator = 15
            Denominator = -14
            Expected = '-15/14'
            IsUnit = $false
        },
        [pscustomobject]@{
            Numerator = 0
            Denominator = 9
            Expected = '0/1'
            IsUnit = $false
        },
        [pscustomobject]@{
            Numerator = 14
            Denominator = 18
            Expected = '7/9'
            IsUnit = $true
        }
    )
    $normalizedTexts = @()
    $unitCount = 0
    foreach ($sample in $localizationSamples) {
        $fraction = Normalize-ZAtPrimeFraction `
            -Numerator $sample.Numerator `
            -Denominator $sample.Denominator `
            -Prime $localPrime
        $fractionText = Get-FractionText -Fraction $fraction
        Assert-Equal `
            -Actual $fractionText `
            -Expected $sample.Expected `
            -Label 'normal form of a fixed Z_(5) fraction'
        Assert-Equal `
            -Actual (
                Get-GreatestCommonDivisor `
                    -Left $fraction.Numerator `
                    -Right $fraction.Denominator
            ) `
            -Expected 1 `
            -Label 'coprime numerator and denominator in Z_(5) normal form'
        Assert-Equal `
            -Actual (
                Get-GreatestCommonDivisor `
                    -Left $fraction.Denominator `
                    -Right $localPrime
            ) `
            -Expected 1 `
            -Label 'admissible denominator in Z_(5)'
        $isUnit = Test-ZAtPrimeUnit `
            -Fraction $fraction `
            -Prime $localPrime
        Assert-Equal `
            -Actual $isUnit `
            -Expected $sample.IsUnit `
            -Label 'unit classification for a fixed Z_(5) fraction'
        if ($isUnit) {
            $inverse = Normalize-ZAtPrimeFraction `
                -Numerator $fraction.Denominator `
                -Denominator $fraction.Numerator `
                -Prime $localPrime
            $product = Normalize-ZAtPrimeFraction `
                -Numerator (
                    $fraction.Numerator * $inverse.Numerator
                ) `
                -Denominator (
                    $fraction.Denominator * $inverse.Denominator
                ) `
                -Prime $localPrime
            Assert-Equal `
                -Actual (Get-FractionText -Fraction $product) `
                -Expected '1/1' `
                -Label 'explicit inverse of a sampled Z_(5) unit'
            $unitCount++
        }
        else {
            Assert-Equal `
                -Actual (
                    Get-Mod `
                        -Value $fraction.Numerator `
                        -Modulus $localPrime
                ) `
                -Expected 0 `
                -Label 'sampled Z_(5) nonunit lies in the maximal ideal'
        }
        $normalizedTexts += $fractionText
    }
    Assert-Equal `
        -Actual $unitCount `
        -Expected 3 `
        -Label 'number of units among the fixed Z_(5) samples'

    Write-Output (
        'CHECK localization_z_at_5: PASS scope=fixed_samples samples={0} units={1} nonunits={2} normalized={3}' -f
        $localizationSamples.Count,
        $unitCount,
        ($localizationSamples.Count - $unitCount),
        ($normalizedTexts -join ';')
    )
    $passedChecks++

    $units = [int[]]@(
        for ($element = 0; $element -lt 8; $element++) {
            if (Test-TruncatedPolynomialUnit -Element $element) {
                $element
            }
        }
    )
    $nilpotents = [int[]]@(
        for ($element = 0; $element -lt 8; $element++) {
            if (Test-TruncatedPolynomialNilpotent -Element $element) {
                $element
            }
        }
    )
    Assert-Equal `
        -Actual ($units -join ',') `
        -Expected '1,3,5,7' `
        -Label 'units of F2[x]/(x^3) in coefficient-bit encoding'
    Assert-Equal `
        -Actual ($nilpotents -join ',') `
        -Expected '0,2,4,6' `
        -Label 'nilpotents of F2[x]/(x^3) in coefficient-bit encoding'

    $idealMasks = [int[]]@(
        for ($mask = 0; $mask -lt 256; $mask++) {
            if (Test-TruncatedPolynomialIdeal -Mask $mask) {
                $mask
            }
        }
    )
    Assert-Equal `
        -Actual $idealMasks.Count `
        -Expected 4 `
        -Label 'number of ideals of F2[x]/(x^3)'
    $idealSizes = [int[]]@(
        $idealMasks |
            ForEach-Object { Get-BitCount -Mask $_ } |
            Sort-Object
    )
    Assert-Equal `
        -Actual ($idealSizes -join ',') `
        -Expected '1,2,4,8' `
        -Label 'ideal sizes of F2[x]/(x^3)'

    $maximalIdealMasks = @()
    foreach ($idealMask in $idealMasks) {
        if ($idealMask -eq 255) {
            continue
        }
        $hasStrictProperSuperideal = $false
        foreach ($candidateMask in $idealMasks) {
            if (
                $candidateMask -eq $idealMask -or
                $candidateMask -eq 255
            ) {
                continue
            }
            if (($idealMask -band $candidateMask) -eq $idealMask) {
                $hasStrictProperSuperideal = $true
                break
            }
        }
        if (-not $hasStrictProperSuperideal) {
            $maximalIdealMasks += $idealMask
        }
    }
    $xIdealElements = [int[]]@(0, 2, 4, 6)
    $xIdealMask = 0
    foreach ($element in $xIdealElements) {
        $xIdealMask = $xIdealMask -bor (1 -shl $element)
    }
    Assert-Equal `
        -Actual $maximalIdealMasks.Count `
        -Expected 1 `
        -Label 'unique maximal ideal of F2[x]/(x^3)'
    Assert-Equal `
        -Actual $maximalIdealMasks[0] `
        -Expected $xIdealMask `
        -Label 'the unique maximal ideal is generated by x'

    # Columns v1=(1,x), v2=(x,1+x^2) reduce to the standard basis mod (x).
    $v1 = [int[]]@(1, 2)
    $v2 = [int[]]@(2, 5)
    $quotientImageKeys = @{}
    for ($firstCoefficient = 0; $firstCoefficient -lt 2; $firstCoefficient++) {
        for (
            $secondCoefficient = 0;
            $secondCoefficient -lt 2;
            $secondCoefficient++
        ) {
            $firstCoordinate = Get-Mod `
                -Value (
                    $firstCoefficient * ($v1[0] -band 1) +
                    $secondCoefficient * ($v2[0] -band 1)
                ) `
                -Modulus 2
            $secondCoordinate = Get-Mod `
                -Value (
                    $firstCoefficient * ($v1[1] -band 1) +
                    $secondCoefficient * ($v2[1] -band 1)
                ) `
                -Modulus 2
            $quotientImageKeys[
                ('{0},{1}' -f $firstCoordinate, $secondCoordinate)
            ] = $true
        }
    }
    Assert-Equal `
        -Actual $quotientImageKeys.Count `
        -Expected 4 `
        -Label 'the sampled lifts generate the two-dimensional residue module'

    $spanKeys = @{}
    for ($firstScalar = 0; $firstScalar -lt 8; $firstScalar++) {
        for ($secondScalar = 0; $secondScalar -lt 8; $secondScalar++) {
            $firstCoordinate = Add-TruncatedPolynomialF2 `
                -Left (
                    Multiply-TruncatedPolynomialF2 `
                        -Left $firstScalar `
                        -Right $v1[0]
                ) `
                -Right (
                    Multiply-TruncatedPolynomialF2 `
                        -Left $secondScalar `
                        -Right $v2[0]
                )
            $secondCoordinate = Add-TruncatedPolynomialF2 `
                -Left (
                    Multiply-TruncatedPolynomialF2 `
                        -Left $firstScalar `
                        -Right $v1[1]
                ) `
                -Right (
                    Multiply-TruncatedPolynomialF2 `
                        -Left $secondScalar `
                        -Right $v2[1]
                )
            $spanKeys[
                ('{0},{1}' -f $firstCoordinate, $secondCoordinate)
            ] = $true
        }
    }
    Assert-Equal `
        -Actual $spanKeys.Count `
        -Expected 64 `
        -Label 'Nakayama lift spans the fixed module R squared'

    Write-Output (
        'CHECK truncated_local_ring: PASS scope=exhaustive_ring_of_8 ring=F2[x]/(x^3) units={0} nilpotents={1} ideals={2} maximal_ideals={3} residue_span={4} module_span={5}' -f
        $units.Count,
        $nilpotents.Count,
        $idealMasks.Count,
        $maximalIdealMasks.Count,
        $quotientImageKeys.Count,
        $spanKeys.Count
    )
    $passedChecks++

    $domainOrder = 12
    $codomainOrder = 18
    $mapMultiplier = 3
    $kernelElements = @()
    $imageSet = @{}
    for ($element = 0; $element -lt $domainOrder; $element++) {
        $image = Get-Mod `
            -Value ($mapMultiplier * $element) `
            -Modulus $codomainOrder
        $imageSet[$image] = $true
        if ($image -eq 0) {
            $kernelElements += $element
        }
    }
    $homomorphismChecks = 0
    for ($left = 0; $left -lt $domainOrder; $left++) {
        for ($right = 0; $right -lt $domainOrder; $right++) {
            $imageOfSum = Get-Mod `
                -Value (
                    $mapMultiplier *
                    (
                        Get-Mod `
                            -Value ($left + $right) `
                            -Modulus $domainOrder
                    )
                ) `
                -Modulus $codomainOrder
            $sumOfImages = Get-Mod `
                -Value (
                    $mapMultiplier * $left +
                    $mapMultiplier * $right
                ) `
                -Modulus $codomainOrder
            Assert-Equal `
                -Actual $imageOfSum `
                -Expected $sumOfImages `
                -Label 'additivity of the fixed cyclic-group map'
            $homomorphismChecks++
        }
    }
    Assert-Equal `
        -Actual ($kernelElements -join ',') `
        -Expected '0,6' `
        -Label 'kernel of multiplication by 3 from Z/12 to Z/18'
    Assert-Equal `
        -Actual $imageSet.Count `
        -Expected 6 `
        -Label 'image size of multiplication by 3 from Z/12 to Z/18'

    $cokernelCosets = @{}
    for ($representative = 0; $representative -lt $codomainOrder; $representative++) {
        $cosetElements = [int[]]@(
            $imageSet.Keys |
                ForEach-Object {
                    Get-Mod `
                        -Value ($representative + [int]$_) `
                        -Modulus $codomainOrder
                } |
                Sort-Object
        )
        $cokernelCosets[$cosetElements -join ','] = $true
    }
    Assert-Equal `
        -Actual $cokernelCosets.Count `
        -Expected 3 `
        -Label 'cokernel size of the fixed cyclic-group map'
    Assert-Equal `
        -Actual $domainOrder `
        -Expected ($kernelElements.Count * $imageSet.Count) `
        -Label 'kernel-image cardinality identity for the fixed map'
    Assert-Equal `
        -Actual $codomainOrder `
        -Expected ($imageSet.Count * $cokernelCosets.Count) `
        -Label 'image-cokernel cardinality identity for the fixed map'
    $eulerLeft = $domainOrder * $cokernelCosets.Count
    $eulerRight = $kernelElements.Count * $codomainOrder
    Assert-Equal `
        -Actual $eulerLeft `
        -Expected $eulerRight `
        -Label 'Euler-type cardinality identity for the fixed map'

    Write-Output (
        'CHECK finite_module_map: PASS scope=exhaustive_fixed_map map=Z12_to_Z18_times_3 hom_pairs={0} kernel={1} image={2} cokernel={3} euler_left={4} euler_right={5}' -f
        $homomorphismChecks,
        $kernelElements.Count,
        $imageSet.Count,
        $cokernelCosets.Count,
        $eulerLeft,
        $eulerRight
    )
    $passedChecks++

    $torCases = [object[]]@(
        [pscustomobject]@{ M = 4; N = 6 },
        [pscustomobject]@{ M = 6; N = 9 },
        [pscustomobject]@{ M = 5; N = 12 },
        [pscustomobject]@{ M = 8; N = 12 },
        [pscustomobject]@{ M = 12; N = 18 }
    )
    $torLabels = @()
    foreach ($torCase in $torCases) {
        # Tensoring 0 -> Z --m--> Z -> Z/m -> 0 with Z/n makes
        # Tor_1 the kernel of multiplication by m on this fixed Z/n.
        $kernel = @()
        $image = @{}
        for ($residue = 0; $residue -lt $torCase.N; $residue++) {
            $mapped = Get-Mod `
                -Value ($torCase.M * $residue) `
                -Modulus $torCase.N
            $image[$mapped] = $true
            if ($mapped -eq 0) {
                $kernel += $residue
            }
        }
        $gcd = Get-GreatestCommonDivisor `
            -Left $torCase.M `
            -Right $torCase.N
        Assert-Equal `
            -Actual $kernel.Count `
            -Expected $gcd `
            -Label (
                'Tor_1 kernel size for the fixed pair ({0},{1})' -f
                $torCase.M,
                $torCase.N
            )
        Assert-Equal `
            -Actual $torCase.N `
            -Expected ($kernel.Count * $image.Count) `
            -Label (
                'kernel-image count for multiplication by {0} on Z/{1}' -f
                $torCase.M,
                $torCase.N
            )
        $torLabels += (
            '({0},{1}):gcd={2}:kernel={3}' -f
            $torCase.M,
            $torCase.N,
            $gcd,
            $kernel.Count
        )
    }

    Write-Output (
        'CHECK tor1_cyclic_samples: PASS scope=five_fixed_resolutions base=Z cases={0} data={1}' -f
        $torCases.Count,
        ($torLabels -join ';')
    )
    $passedChecks++

    Write-Output (
        'SUMMARY checks={0} passed={1} failed=0' -f
        $totalChecks,
        $passedChecks
    )
}
catch {
    $message = $_.Exception.Message -replace '\r?\n', ' '
    Write-Output ('CHECK failure: FAIL message={0}' -f $message)
    Write-Output (
        'SUMMARY checks={0} passed={1} failed=1' -f
        $totalChecks,
        $passedChecks
    )
    exit 1
}
