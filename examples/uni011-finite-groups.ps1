[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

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

function Get-PermutationKey {
    param([int[]]$Permutation)

    return ($Permutation -join '')
}

function Compose-Permutations {
    param(
        [int[]]$Left,
        [int[]]$Right
    )

    return [int[]]@(
        $Left[$Right[0]],
        $Left[$Right[1]],
        $Left[$Right[2]]
    )
}

function Get-InversePermutation {
    param([int[]]$Permutation)

    $inverse = [int[]]@(0, 0, 0)
    for ($index = 0; $index -lt 3; $index++) {
        $inverse[$Permutation[$index]] = $index
    }
    return $inverse
}

function Get-PermutationOrder {
    param([int[]]$Permutation)

    $identityKey = '012'
    $power = [int[]]@(0, 1, 2)
    for ($order = 1; $order -le 6; $order++) {
        $power = Compose-Permutations -Left $Permutation -Right $power
        if ((Get-PermutationKey -Permutation $power) -eq $identityKey) {
            return $order
        }
    }
    throw 'A permutation of three letters must have order at most 6.'
}

function Test-IsSubgroup {
    param(
        [object[]]$Members,
        [hashtable]$ElementByKey
    )

    $memberKeys = @{}
    foreach ($member in $Members) {
        $memberKeys[(Get-PermutationKey -Permutation $member)] = $true
    }
    if (-not $memberKeys.ContainsKey('012')) {
        return $false
    }

    foreach ($member in $Members) {
        $inverseKey = Get-PermutationKey -Permutation (
            Get-InversePermutation -Permutation $member
        )
        if (-not $memberKeys.ContainsKey($inverseKey)) {
            return $false
        }

        foreach ($other in $Members) {
            $productKey = Get-PermutationKey -Permutation (
                Compose-Permutations -Left $member -Right $other
            )
            if (-not $ElementByKey.ContainsKey($productKey)) {
                return $false
            }
            if (-not $memberKeys.ContainsKey($productKey)) {
                return $false
            }
        }
    }
    return $true
}

function Get-CharacterInnerProduct {
    param(
        [int[]]$Left,
        [int[]]$Right,
        [int[]]$ClassSizes
    )

    $weightedSum = 0
    for ($index = 0; $index -lt $ClassSizes.Count; $index++) {
        $weightedSum +=
            $ClassSizes[$index] *
            $Left[$index] *
            $Right[$index]
    }
    Assert-Equal `
        -Actual ($weightedSum % 6) `
        -Expected 0 `
        -Label 'integrality of the S3 character inner product'
    return [int]($weightedSum / 6)
}

function Get-Mod3 {
    param([int]$Value)

    $remainder = $Value % 3
    if ($remainder -lt 0) {
        $remainder += 3
    }
    return $remainder
}

function Get-VectorKey {
    param([int[]]$Vector)

    return ('{0},{1}' -f $Vector[0], $Vector[1])
}

function Add-VectorsMod3 {
    param(
        [int[]]$Left,
        [int[]]$Right
    )

    return [int[]]@(
        (Get-Mod3 -Value ($Left[0] + $Right[0])),
        (Get-Mod3 -Value ($Left[1] + $Right[1]))
    )
}

function Multiply-VectorMod3 {
    param(
        [int]$Scalar,
        [int[]]$Vector
    )

    return [int[]]@(
        (Get-Mod3 -Value ($Scalar * $Vector[0])),
        (Get-Mod3 -Value ($Scalar * $Vector[1]))
    )
}

function Apply-UnipotentGenerator {
    param([int[]]$Vector)

    # Column-vector action of J = [[1,1],[0,1]] over F_3.
    return [int[]]@(
        (Get-Mod3 -Value ($Vector[0] + $Vector[1])),
        (Get-Mod3 -Value $Vector[1])
    )
}

function Get-LineDataMod3 {
    param([int[]]$Generator)

    $vectors = [object[]]@(
        ,(Multiply-VectorMod3 -Scalar 0 -Vector $Generator)
        ,(Multiply-VectorMod3 -Scalar 1 -Vector $Generator)
        ,(Multiply-VectorMod3 -Scalar 2 -Vector $Generator)
    )
    $keys = [string[]]@(
        $vectors |
            ForEach-Object { Get-VectorKey -Vector $_ } |
            Sort-Object
    )
    return [pscustomobject]@{
        Key = $keys -join ';'
        Vectors = $vectors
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

function Get-LeastCommonMultiple {
    param(
        [int]$Left,
        [int]$Right
    )

    if ($Left -eq 0 -or $Right -eq 0) {
        return 0
    }
    $gcd = Get-GreatestCommonDivisor -Left $Left -Right $Right
    return [int](($Left / $gcd) * $Right)
}

function Get-CyclicElementOrder {
    param(
        [int]$Coordinate,
        [int]$Modulus
    )

    if ($Coordinate -eq 0) {
        return 1
    }
    $gcd = Get-GreatestCommonDivisor `
        -Left $Coordinate `
        -Right $Modulus
    return [int]($Modulus / $gcd)
}

function Get-ProductElementOrder {
    param(
        [int[]]$Coordinates,
        [int[]]$Moduli
    )

    $order = 1
    for ($index = 0; $index -lt $Moduli.Count; $index++) {
        $factorOrder = Get-CyclicElementOrder `
            -Coordinate $Coordinates[$index] `
            -Modulus $Moduli[$index]
        $order = Get-LeastCommonMultiple `
            -Left $order `
            -Right $factorOrder
    }
    return $order
}

function Get-OrderDistribution {
    param([int[]]$Moduli)

    $counts = @{}
    $elementCount = 0
    for ($first = 0; $first -lt $Moduli[0]; $first++) {
        for ($second = 0; $second -lt $Moduli[1]; $second++) {
            for ($third = 0; $third -lt $Moduli[2]; $third++) {
                $coordinates = [int[]]@($first, $second, $third)
                $order = Get-ProductElementOrder `
                    -Coordinates $coordinates `
                    -Moduli $Moduli
                if (-not $counts.ContainsKey($order)) {
                    $counts[$order] = 0
                }
                $counts[$order]++
                $elementCount++
            }
        }
    }

    $parts = @(
        $counts.Keys |
            Sort-Object { [int]$_ } |
            ForEach-Object {
                '{0}:{1}' -f $_, $counts[$_]
            }
    )
    return [pscustomobject]@{
        ElementCount = $elementCount
        Text = $parts -join ','
        MaximumOrder = [int](
            $counts.Keys |
                Sort-Object { [int]$_ } |
                Select-Object -Last 1
        )
    }
}

$totalChecks = 5
$passedChecks = 0

try {
    $s3 = [object[]]@(
        for ($first = 0; $first -lt 3; $first++) {
            for ($second = 0; $second -lt 3; $second++) {
                for ($third = 0; $third -lt 3; $third++) {
                    if (
                        $first -ne $second -and
                        $first -ne $third -and
                        $second -ne $third
                    ) {
                        ,([int[]]@($first, $second, $third))
                    }
                }
            }
        }
    )
    $elementByKey = @{}
    foreach ($permutation in $s3) {
        $elementByKey[(Get-PermutationKey -Permutation $permutation)] =
            $permutation
    }
    Assert-Equal -Actual $s3.Count -Expected 6 -Label 'number of S3 elements'
    Assert-Equal `
        -Actual $elementByKey.Count `
        -Expected 6 `
        -Label 'distinct S3 permutation keys'

    $closureChecks = 0
    foreach ($left in $s3) {
        foreach ($right in $s3) {
            $productKey = Get-PermutationKey -Permutation (
                Compose-Permutations -Left $left -Right $right
            )
            Assert-True `
                -Condition $elementByKey.ContainsKey($productKey) `
                -Label ('S3 closure at {0},{1}' -f
                    (Get-PermutationKey -Permutation $left),
                    (Get-PermutationKey -Permutation $right))
            $closureChecks++
        }
    }

    $associativityChecks = 0
    foreach ($firstPermutation in $s3) {
        foreach ($secondPermutation in $s3) {
            foreach ($thirdPermutation in $s3) {
                $leftAssociated = Compose-Permutations `
                    -Left (
                        Compose-Permutations `
                            -Left $firstPermutation `
                            -Right $secondPermutation
                    ) `
                    -Right $thirdPermutation
                $rightAssociated = Compose-Permutations `
                    -Left $firstPermutation `
                    -Right (
                        Compose-Permutations `
                            -Left $secondPermutation `
                            -Right $thirdPermutation
                    )
                Assert-Equal `
                    -Actual (
                        Get-PermutationKey -Permutation $leftAssociated
                    ) `
                    -Expected (
                        Get-PermutationKey -Permutation $rightAssociated
                    ) `
                    -Label 'S3 associativity'
                $associativityChecks++
            }
        }
    }

    $identity = [int[]]@(0, 1, 2)
    $identityChecks = 0
    $inverseChecks = 0
    foreach ($permutation in $s3) {
        $leftIdentity = Compose-Permutations `
            -Left $identity `
            -Right $permutation
        $rightIdentity = Compose-Permutations `
            -Left $permutation `
            -Right $identity
        Assert-Equal `
            -Actual (Get-PermutationKey -Permutation $leftIdentity) `
            -Expected (Get-PermutationKey -Permutation $permutation) `
            -Label 'left identity in S3'
        Assert-Equal `
            -Actual (Get-PermutationKey -Permutation $rightIdentity) `
            -Expected (Get-PermutationKey -Permutation $permutation) `
            -Label 'right identity in S3'
        $identityChecks += 2

        $inverse = Get-InversePermutation -Permutation $permutation
        $leftInverse = Compose-Permutations `
            -Left $inverse `
            -Right $permutation
        $rightInverse = Compose-Permutations `
            -Left $permutation `
            -Right $inverse
        Assert-Equal `
            -Actual (Get-PermutationKey -Permutation $leftInverse) `
            -Expected '012' `
            -Label 'left inverse in S3'
        Assert-Equal `
            -Actual (Get-PermutationKey -Permutation $rightInverse) `
            -Expected '012' `
            -Label 'right inverse in S3'
        $inverseChecks++
    }
    Assert-Equal -Actual $closureChecks -Expected 36 -Label 'S3 closure checks'
    Assert-Equal `
        -Actual $associativityChecks `
        -Expected 216 `
        -Label 'S3 associativity checks'
    Assert-Equal `
        -Actual $identityChecks `
        -Expected 12 `
        -Label 'S3 identity checks'
    Assert-Equal `
        -Actual $inverseChecks `
        -Expected 6 `
        -Label 'S3 inverse checks'

    Write-Output (
        'CHECK s3_group_axioms: PASS elements=6 closure={0} associativity={1} identity={2} inverses={3}' -f
        $closureChecks,
        $associativityChecks,
        $identityChecks,
        $inverseChecks
    )
    $passedChecks++

    $subgroups = @(
        for ($mask = 0; $mask -lt 64; $mask++) {
            $members = [object[]]@(
                for ($index = 0; $index -lt $s3.Count; $index++) {
                    if (($mask -band (1 -shl $index)) -ne 0) {
                        ,$s3[$index]
                    }
                }
            )
            if (
                $members.Count -gt 0 -and
                (Test-IsSubgroup `
                    -Members $members `
                    -ElementByKey $elementByKey)
            ) {
                $keys = [string[]]@(
                    $members |
                        ForEach-Object {
                            Get-PermutationKey -Permutation $_
                        } |
                        Sort-Object
                )
                [pscustomobject]@{
                    Count = $members.Count
                    Key = $keys -join '|'
                    Members = $members
                }
            }
        }
    )
    $subgroupOrders = [int[]]@(
        $subgroups |
            ForEach-Object { $_.Count } |
            Sort-Object
    )
    Assert-Equal `
        -Actual $subgroups.Count `
        -Expected 6 `
        -Label 'number of subgroups of S3'
    Assert-Equal `
        -Actual ($subgroupOrders -join ',') `
        -Expected '1,2,2,2,3,6' `
        -Label 'orders of subgroups of S3'
    foreach ($subgroup in $subgroups) {
        Assert-Equal `
            -Actual (6 % $subgroup.Count) `
            -Expected 0 `
            -Label 'Lagrange divisibility for S3 subgroups'
    }

    $unseenKeys = @{}
    foreach ($key in $elementByKey.Keys) {
        $unseenKeys[$key] = $true
    }
    $conjugacyClasses = @()
    foreach ($representativeKey in ($elementByKey.Keys | Sort-Object)) {
        if (-not $unseenKeys.ContainsKey($representativeKey)) {
            continue
        }
        $representative = $elementByKey[$representativeKey]
        $classKeySet = @{}
        foreach ($conjugator in $s3) {
            $conjugatorInverse =
                Get-InversePermutation -Permutation $conjugator
            $conjugate = Compose-Permutations `
                -Left (
                    Compose-Permutations `
                        -Left $conjugator `
                        -Right $representative
                ) `
                -Right $conjugatorInverse
            $classKeySet[
                (Get-PermutationKey -Permutation $conjugate)
            ] = $true
        }
        $classKeys = [string[]]@($classKeySet.Keys | Sort-Object)
        foreach ($classKey in $classKeys) {
            [void]$unseenKeys.Remove($classKey)
        }
        $classOrders = [int[]]@(
            $classKeys |
                ForEach-Object {
                    Get-PermutationOrder `
                        -Permutation $elementByKey[$_]
                } |
                Sort-Object -Unique
        )
        Assert-Equal `
            -Actual $classOrders.Count `
            -Expected 1 `
            -Label 'constant element order on an S3 conjugacy class'
        $conjugacyClasses += [pscustomobject]@{
            Size = $classKeys.Count
            ElementOrder = $classOrders[0]
            Keys = $classKeys
        }
    }
    $classSizes = [int[]]@(
        $conjugacyClasses |
            ForEach-Object { $_.Size } |
            Sort-Object
    )
    $classOrderSizes = @(
        $conjugacyClasses |
            Sort-Object ElementOrder |
            ForEach-Object {
                '{0}:{1}' -f $_.ElementOrder, $_.Size
            }
    ) -join ','
    Assert-Equal `
        -Actual $conjugacyClasses.Count `
        -Expected 3 `
        -Label 'number of S3 conjugacy classes'
    Assert-Equal `
        -Actual ($classSizes -join ',') `
        -Expected '1,2,3' `
        -Label 'sizes of S3 conjugacy classes'
    Assert-Equal `
        -Actual $classOrderSizes `
        -Expected '1:1,2:3,3:2' `
        -Label 'element orders and sizes of S3 conjugacy classes'

    $sylow2Subgroups = @(
        $subgroups |
            Where-Object { $_.Count -eq 2 }
    )
    $sylow3Subgroups = @(
        $subgroups |
            Where-Object { $_.Count -eq 3 }
    )
    Assert-Equal `
        -Actual $sylow2Subgroups.Count `
        -Expected 3 `
        -Label 'number of Sylow 2-subgroups in S3'
    Assert-Equal `
        -Actual $sylow3Subgroups.Count `
        -Expected 1 `
        -Label 'number of Sylow 3-subgroups in S3'
    Assert-Equal `
        -Actual (3 % $sylow2Subgroups.Count) `
        -Expected 0 `
        -Label 'Sylow divisibility for p=2'
    Assert-Equal `
        -Actual ($sylow2Subgroups.Count % 2) `
        -Expected 1 `
        -Label 'Sylow congruence for p=2'
    Assert-Equal `
        -Actual (2 % $sylow3Subgroups.Count) `
        -Expected 0 `
        -Label 'Sylow divisibility for p=3'
    Assert-Equal `
        -Actual ($sylow3Subgroups.Count % 3) `
        -Expected 1 `
        -Label 'Sylow congruence for p=3'

    Write-Output (
        'CHECK s3_structure: PASS subgroups={0} subgroup_orders={1} classes={2} class_order_sizes={3} sylow_n2={4} sylow_n3={5}' -f
        $subgroups.Count,
        ($subgroupOrders -join ','),
        $conjugacyClasses.Count,
        $classOrderSizes,
        $sylow2Subgroups.Count,
        $sylow3Subgroups.Count
    )
    $passedChecks++

    # Class order: identity, transpositions, 3-cycles.
    $characterClassSizes = [int[]]@(1, 3, 2)
    $characters = [object[]]@(
        [pscustomobject]@{
            Name = 'trivial'
            Values = [int[]]@(1, 1, 1)
        },
        [pscustomobject]@{
            Name = 'sign'
            Values = [int[]]@(1, -1, 1)
        },
        [pscustomobject]@{
            Name = 'standard'
            Values = [int[]]@(2, 0, -1)
        }
    )

    $orthogonalityChecks = 0
    for ($row = 0; $row -lt $characters.Count; $row++) {
        for ($column = 0; $column -lt $characters.Count; $column++) {
            $innerProduct = Get-CharacterInnerProduct `
                -Left $characters[$row].Values `
                -Right $characters[$column].Values `
                -ClassSizes $characterClassSizes
            $expectedInnerProduct = if ($row -eq $column) { 1 } else { 0 }
            Assert-Equal `
                -Actual $innerProduct `
                -Expected $expectedInnerProduct `
                -Label ('character orthogonality {0},{1}' -f
                    $characters[$row].Name,
                    $characters[$column].Name)
            $orthogonalityChecks++
        }
    }

    $degreeSquareSum = 0
    foreach ($character in $characters) {
        $degreeSquareSum += $character.Values[0] * $character.Values[0]
    }
    Assert-Equal `
        -Actual $degreeSquareSum `
        -Expected 6 `
        -Label 'sum of squares of irreducible S3 degrees'

    $standardTensorSquare = [int[]]@(
        (
            $characters[2].Values[0] *
            $characters[2].Values[0]
        ),
        (
            $characters[2].Values[1] *
            $characters[2].Values[1]
        ),
        (
            $characters[2].Values[2] *
            $characters[2].Values[2]
        )
    )
    $tensorMultiplicities = [int[]]@(
        foreach ($character in $characters) {
            Get-CharacterInnerProduct `
                -Left $standardTensorSquare `
                -Right $character.Values `
                -ClassSizes $characterClassSizes
        }
    )
    Assert-Equal `
        -Actual ($tensorMultiplicities -join ',') `
        -Expected '1,1,1' `
        -Label 'standard tensor-square multiplicities'
    for ($classIndex = 0; $classIndex -lt 3; $classIndex++) {
        $reconstructedValue = 0
        for (
            $characterIndex = 0;
            $characterIndex -lt $characters.Count;
            $characterIndex++
        ) {
            $reconstructedValue +=
                $tensorMultiplicities[$characterIndex] *
                $characters[$characterIndex].Values[$classIndex]
        }
        Assert-Equal `
            -Actual $reconstructedValue `
            -Expected $standardTensorSquare[$classIndex] `
            -Label 'reconstruction of the standard tensor-square character'
    }

    $regularCharacter = [int[]]@(6, 0, 0)
    $regularMultiplicities = [int[]]@(
        foreach ($character in $characters) {
            Get-CharacterInnerProduct `
                -Left $regularCharacter `
                -Right $character.Values `
                -ClassSizes $characterClassSizes
        }
    )
    Assert-Equal `
        -Actual ($regularMultiplicities -join ',') `
        -Expected '1,1,2' `
        -Label 'regular S3 representation multiplicities'
    for ($classIndex = 0; $classIndex -lt 3; $classIndex++) {
        $reconstructedValue = 0
        for (
            $characterIndex = 0;
            $characterIndex -lt $characters.Count;
            $characterIndex++
        ) {
            $reconstructedValue +=
                $regularMultiplicities[$characterIndex] *
                $characters[$characterIndex].Values[$classIndex]
        }
        Assert-Equal `
            -Actual $reconstructedValue `
            -Expected $regularCharacter[$classIndex] `
            -Label 'reconstruction of the regular S3 character'
    }

    Write-Output (
        'CHECK s3_characters: PASS orthogonality={0} degree_square_sum={1} standard_tensor_square={2} regular_multiplicities={3}' -f
        $orthogonalityChecks,
        $degreeSquareSum,
        ($tensorMultiplicities -join ','),
        ($regularMultiplicities -join ',')
    )
    $passedChecks++

    $allVectors = [object[]]@(
        for ($first = 0; $first -lt 3; $first++) {
            for ($second = 0; $second -lt 3; $second++) {
                ,([int[]]@($first, $second))
            }
        }
    )
    foreach ($vector in $allVectors) {
        $image = [int[]]$vector
        for ($power = 0; $power -lt 3; $power++) {
            $image = Apply-UnipotentGenerator -Vector $image
        }
        Assert-Equal `
            -Actual (Get-VectorKey -Vector $image) `
            -Expected (Get-VectorKey -Vector $vector) `
            -Label 'J cubed is the identity over F3'
    }
    Assert-True `
        -Condition (
            (Get-VectorKey -Vector (
                Apply-UnipotentGenerator -Vector ([int[]]@(0, 1))
            )) -ne '0,1'
        ) `
        -Label 'the unipotent generator is not the identity'

    $linesByKey = @{}
    foreach ($vector in $allVectors) {
        if ((Get-VectorKey -Vector $vector) -eq '0,0') {
            continue
        }
        $lineData = Get-LineDataMod3 -Generator $vector
        if (-not $linesByKey.ContainsKey($lineData.Key)) {
            $linesByKey[$lineData.Key] = $lineData
        }
    }
    Assert-Equal `
        -Actual $linesByKey.Count `
        -Expected 4 `
        -Label 'number of lines in F3 squared'

    $invariantLineData =
        Get-LineDataMod3 -Generator ([int[]]@(1, 0))
    Assert-True `
        -Condition $linesByKey.ContainsKey($invariantLineData.Key) `
        -Label 'the fixed line belongs to the enumerated projective lines'
    $invariantLineKeys = @{}
    foreach ($vector in $invariantLineData.Vectors) {
        $invariantLineKeys[(Get-VectorKey -Vector $vector)] = $true
        Assert-True `
            -Condition $invariantLineKeys.ContainsKey(
                (Get-VectorKey -Vector (
                    Apply-UnipotentGenerator -Vector $vector
                ))
            ) `
            -Label 'the line spanned by e1 is invariant'
    }

    $complementCount = 0
    $invariantComplementCount = 0
    foreach ($lineKey in ($linesByKey.Keys | Sort-Object)) {
        if ($lineKey -eq $invariantLineData.Key) {
            continue
        }
        $candidate = $linesByKey[$lineKey]
        $intersectionCount = @(
            $candidate.Vectors |
                Where-Object {
                    $invariantLineKeys.ContainsKey(
                        (Get-VectorKey -Vector $_)
                    )
                }
        ).Count
        Assert-Equal `
            -Actual $intersectionCount `
            -Expected 1 `
            -Label 'a complementary line intersects the fixed line in zero'

        $sumKeys = @{}
        foreach ($fixedVector in $invariantLineData.Vectors) {
            foreach ($candidateVector in $candidate.Vectors) {
                $sum = Add-VectorsMod3 `
                    -Left $fixedVector `
                    -Right $candidateVector
                $sumKeys[(Get-VectorKey -Vector $sum)] = $true
            }
        }
        Assert-Equal `
            -Actual $sumKeys.Count `
            -Expected 9 `
            -Label 'a complementary line spans F3 squared with the fixed line'

        $candidateKeys = @{}
        foreach ($candidateVector in $candidate.Vectors) {
            $candidateKeys[
                (Get-VectorKey -Vector $candidateVector)
            ] = $true
        }
        $isInvariant = $true
        foreach ($candidateVector in $candidate.Vectors) {
            $imageKey = Get-VectorKey -Vector (
                Apply-UnipotentGenerator -Vector $candidateVector
            )
            if (-not $candidateKeys.ContainsKey($imageKey)) {
                $isInvariant = $false
                break
            }
        }
        if ($isInvariant) {
            $invariantComplementCount++
        }
        $complementCount++
    }
    Assert-Equal `
        -Actual $complementCount `
        -Expected 3 `
        -Label 'number of complements to the fixed line over F3'
    Assert-Equal `
        -Actual $invariantComplementCount `
        -Expected 0 `
        -Label 'absence of an invariant complement in characteristic 3'

    Write-Output (
        'CHECK modular_c3: PASS field=F3 vectors={0} lines={1} complements={2} invariant_complements={3} generator_order=3' -f
        $allVectors.Count,
        $linesByKey.Count,
        $complementCount,
        $invariantComplementCount
    )
    $passedChecks++

    $abelianGroups = [object[]]@(
        [pscustomobject]@{
            Name = 'C8'
            Moduli = [int[]]@(8, 1, 1)
            Expected = '1:1,2:1,4:2,8:4'
            Exponent = 8
        },
        [pscustomobject]@{
            Name = 'C4xC2'
            Moduli = [int[]]@(4, 2, 1)
            Expected = '1:1,2:3,4:4'
            Exponent = 4
        },
        [pscustomobject]@{
            Name = 'C2^3'
            Moduli = [int[]]@(2, 2, 2)
            Expected = '1:1,2:7'
            Exponent = 2
        }
    )
    $distributionKeys = @{}
    $distributionLabels = @()
    foreach ($group in $abelianGroups) {
        $distribution =
            Get-OrderDistribution -Moduli $group.Moduli
        Assert-Equal `
            -Actual $distribution.ElementCount `
            -Expected 8 `
            -Label ('element count of ' + $group.Name)
        Assert-Equal `
            -Actual $distribution.Text `
            -Expected $group.Expected `
            -Label ('element-order distribution of ' + $group.Name)
        Assert-Equal `
            -Actual $distribution.MaximumOrder `
            -Expected $group.Exponent `
            -Label ('exponent of ' + $group.Name)
        $distributionKeys[$distribution.Text] = $true
        $distributionLabels += (
            '{0}[{1}]' -f
            $group.Name,
            $distribution.Text
        )
    }
    Assert-Equal `
        -Actual $distributionKeys.Count `
        -Expected 3 `
        -Label 'distinct order distributions for the abelian groups of order 8'

    Write-Output (
        'CHECK abelian_order_8: PASS groups={0} distinct_distributions={1} distributions={2}' -f
        $abelianGroups.Count,
        $distributionKeys.Count,
        ($distributionLabels -join ';')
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
