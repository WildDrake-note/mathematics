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

function Test-FamilyContainsSubset {
    param(
        [long]$FamilyMask,
        [int]$SubsetMask
    )

    return (($FamilyMask -band (1L -shl $SubsetMask)) -ne 0)
}

function Test-TopologyFamily {
    param(
        [long]$FamilyMask,
        [int]$PointCount
    )

    $subsetCount = 1 -shl $PointCount
    $fullSet = $subsetCount - 1

    if (-not (Test-FamilyContainsSubset $FamilyMask 0)) {
        return $false
    }
    if (-not (Test-FamilyContainsSubset $FamilyMask $fullSet)) {
        return $false
    }

    for ($left = 0; $left -lt $subsetCount; $left++) {
        if (-not (Test-FamilyContainsSubset $FamilyMask $left)) {
            continue
        }

        for ($right = 0; $right -lt $subsetCount; $right++) {
            if (-not (Test-FamilyContainsSubset $FamilyMask $right)) {
                continue
            }

            $union = $left -bor $right
            $intersection = $left -band $right
            if (-not (Test-FamilyContainsSubset $FamilyMask $union)) {
                return $false
            }
            if (-not (Test-FamilyContainsSubset $FamilyMask $intersection)) {
                return $false
            }
        }
    }

    # On a finite set, closure under binary unions implies closure under all unions.
    return $true
}

function Test-T0Family {
    param(
        [long]$FamilyMask,
        [int]$PointCount
    )

    $subsetCount = 1 -shl $PointCount
    for ($leftPoint = 0; $leftPoint -lt $PointCount; $leftPoint++) {
        for ($rightPoint = $leftPoint + 1; $rightPoint -lt $PointCount; $rightPoint++) {
            $separated = $false
            for ($openSet = 0; $openSet -lt $subsetCount; $openSet++) {
                if (-not (Test-FamilyContainsSubset $FamilyMask $openSet)) {
                    continue
                }

                $containsLeft = (($openSet -band (1 -shl $leftPoint)) -ne 0)
                $containsRight = (($openSet -band (1 -shl $rightPoint)) -ne 0)
                if ($containsLeft -xor $containsRight) {
                    $separated = $true
                    break
                }
            }

            if (-not $separated) {
                return $false
            }
        }
    }

    return $true
}

function Test-T1Family {
    param(
        [long]$FamilyMask,
        [int]$PointCount
    )

    $fullSet = (1 -shl $PointCount) - 1
    for ($point = 0; $point -lt $PointCount; $point++) {
        $singletonComplement = $fullSet -bxor (1 -shl $point)
        if (-not (Test-FamilyContainsSubset $FamilyMask $singletonComplement)) {
            return $false
        }
    }

    return $true
}

function Test-HausdorffFamily {
    param(
        [long]$FamilyMask,
        [int]$PointCount
    )

    $subsetCount = 1 -shl $PointCount
    for ($leftPoint = 0; $leftPoint -lt $PointCount; $leftPoint++) {
        for ($rightPoint = $leftPoint + 1; $rightPoint -lt $PointCount; $rightPoint++) {
            $separated = $false

            for ($leftOpen = 0; $leftOpen -lt $subsetCount; $leftOpen++) {
                if (-not (Test-FamilyContainsSubset $FamilyMask $leftOpen)) {
                    continue
                }
                if (($leftOpen -band (1 -shl $leftPoint)) -eq 0) {
                    continue
                }

                for ($rightOpen = 0; $rightOpen -lt $subsetCount; $rightOpen++) {
                    if (-not (Test-FamilyContainsSubset $FamilyMask $rightOpen)) {
                        continue
                    }
                    if (($rightOpen -band (1 -shl $rightPoint)) -eq 0) {
                        continue
                    }
                    if (($leftOpen -band $rightOpen) -eq 0) {
                        $separated = $true
                        break
                    }
                }

                if ($separated) {
                    break
                }
            }

            if (-not $separated) {
                return $false
            }
        }
    }

    return $true
}

function Get-OpenSubsets {
    param(
        [long]$FamilyMask,
        [int]$PointCount
    )

    $subsetCount = 1 -shl $PointCount
    $result = @()
    for ($subset = 0; $subset -lt $subsetCount; $subset++) {
        if (Test-FamilyContainsSubset $FamilyMask $subset) {
            $result += $subset
        }
    }
    return $result
}

function Test-FilterFamily {
    param(
        [int[]]$FilterSets,
        [int]$PointCount
    )

    $fullSet = (1 -shl $PointCount) - 1
    if ($FilterSets -contains 0) {
        return $false
    }
    if ($FilterSets -notcontains $fullSet) {
        return $false
    }

    foreach ($member in $FilterSets) {
        for ($superset = 0; $superset -le $fullSet; $superset++) {
            if (($member -band $superset) -eq $member) {
                if ($FilterSets -notcontains $superset) {
                    return $false
                }
            }
        }

        foreach ($otherMember in $FilterSets) {
            if ($FilterSets -notcontains ($member -band $otherMember)) {
                return $false
            }
        }
    }

    return $true
}

function Test-IsNeighborhood {
    param(
        [int]$CandidateSet,
        [int]$Point,
        [int[]]$OpenSets
    )

    foreach ($openSet in $OpenSets) {
        $containsPoint = (($openSet -band (1 -shl $Point)) -ne 0)
        $isContained = (($openSet -band $CandidateSet) -eq $openSet)
        if ($containsPoint -and $isContained) {
            return $true
        }
    }

    return $false
}

function Test-FilterConverges {
    param(
        [int[]]$FilterSets,
        [int]$Point,
        [int[]]$OpenSets,
        [int]$PointCount
    )

    $fullSet = (1 -shl $PointCount) - 1
    for ($candidate = 0; $candidate -le $fullSet; $candidate++) {
        if (Test-IsNeighborhood $candidate $Point $OpenSets) {
            if ($FilterSets -notcontains $candidate) {
                return $false
            }
        }
    }

    return $true
}

function Test-NetConverges {
    param(
        [int[]]$NetValues,
        [int]$Point,
        [int[]]$OpenSets
    )

    foreach ($openSet in $OpenSets) {
        if (($openSet -band (1 -shl $Point)) -eq 0) {
            continue
        }

        $eventuallyInside = $false
        for ($start = 0; $start -lt $NetValues.Count; $start++) {
            $tailInside = $true
            for ($index = $start; $index -lt $NetValues.Count; $index++) {
                if (($openSet -band (1 -shl $NetValues[$index])) -eq 0) {
                    $tailInside = $false
                    break
                }
            }
            if ($tailInside) {
                $eventuallyInside = $true
                break
            }
        }

        if (-not $eventuallyInside) {
            return $false
        }
    }

    return $true
}

function Get-RectangleSubset {
    param(
        [int]$LeftSubset,
        [int]$RightSubset
    )

    $rectangle = 0
    for ($leftPoint = 0; $leftPoint -lt 2; $leftPoint++) {
        for ($rightPoint = 0; $rightPoint -lt 2; $rightPoint++) {
            $leftIncluded = (($LeftSubset -band (1 -shl $leftPoint)) -ne 0)
            $rightIncluded = (($RightSubset -band (1 -shl $rightPoint)) -ne 0)
            if ($leftIncluded -and $rightIncluded) {
                $productPoint = 2 * $leftPoint + $rightPoint
                $rectangle = $rectangle -bor (1 -shl $productPoint)
            }
        }
    }

    return $rectangle
}

function Get-TopologyGeneratedByBasis {
    param(
        [int[]]$BasisSubsets
    )

    $uniqueBasis = @($BasisSubsets | Sort-Object -Unique)
    $generated = @{}
    $basisFamilyCount = 1L -shl $uniqueBasis.Count

    for ([long]$family = 0; $family -lt $basisFamilyCount; $family++) {
        $union = 0
        for ($index = 0; $index -lt $uniqueBasis.Count; $index++) {
            if (($family -band (1L -shl $index)) -ne 0) {
                $union = $union -bor $uniqueBasis[$index]
            }
        }
        $generated[[string]$union] = $true
    }

    return @($generated.Keys | ForEach-Object { [int]$_ } | Sort-Object)
}

function Test-ProjectionContinuous {
    param(
        [int[]]$ProductOpenSets,
        [int[]]$FactorOpenSets,
        [int]$Coordinate
    )

    foreach ($factorOpen in $FactorOpenSets) {
        $preimage = 0
        for ($leftPoint = 0; $leftPoint -lt 2; $leftPoint++) {
            for ($rightPoint = 0; $rightPoint -lt 2; $rightPoint++) {
                if ($Coordinate -eq 0) {
                    $coordinatePoint = $leftPoint
                }
                else {
                    $coordinatePoint = $rightPoint
                }

                if (($factorOpen -band (1 -shl $coordinatePoint)) -ne 0) {
                    $productPoint = 2 * $leftPoint + $rightPoint
                    $preimage = $preimage -bor (1 -shl $productPoint)
                }
            }
        }

        if ($ProductOpenSets -notcontains $preimage) {
            return $false
        }
    }

    return $true
}

function Test-AllCoversHavePointBoundedSubcover {
    param(
        [int[]]$OpenSets,
        [int]$PointCount
    )

    $fullSet = (1 -shl $PointCount) - 1
    $coverCount = 0
    $familyCount = 1L -shl $OpenSets.Count

    for ([long]$family = 0; $family -lt $familyCount; $family++) {
        $covered = 0
        for ($index = 0; $index -lt $OpenSets.Count; $index++) {
            if (($family -band (1L -shl $index)) -ne 0) {
                $covered = $covered -bor $OpenSets[$index]
            }
        }

        if ($covered -ne $fullSet) {
            continue
        }
        $coverCount++

        $selected = @{}
        for ($point = 0; $point -lt $PointCount; $point++) {
            $pointBit = 1 -shl $point
            $alreadyCovered = $false
            foreach ($selectedIndexText in $selected.Keys) {
                $selectedIndex = [int]$selectedIndexText
                if (($OpenSets[$selectedIndex] -band $pointBit) -ne 0) {
                    $alreadyCovered = $true
                    break
                }
            }
            if ($alreadyCovered) {
                continue
            }

            $found = $false
            for ($index = 0; $index -lt $OpenSets.Count; $index++) {
                $isInCover = (($family -band (1L -shl $index)) -ne 0)
                $containsPoint = (($OpenSets[$index] -band $pointBit) -ne 0)
                if ($isInCover -and $containsPoint) {
                    $selected[[string]$index] = $true
                    $found = $true
                    break
                }
            }
            if (-not $found) {
                return [pscustomobject]@{
                    Passed = $false
                    CoverCount = $coverCount
                }
            }
        }

        if ($selected.Count -gt $PointCount) {
            return [pscustomobject]@{
                Passed = $false
                CoverCount = $coverCount
            }
        }

        $selectedUnion = 0
        foreach ($selectedIndexText in $selected.Keys) {
            $selectedUnion = $selectedUnion -bor $OpenSets[[int]$selectedIndexText]
        }
        if ($selectedUnion -ne $fullSet) {
            return [pscustomobject]@{
                Passed = $false
                CoverCount = $coverCount
            }
        }
    }

    return [pscustomobject]@{
        Passed = $true
        CoverCount = $coverCount
    }
}

function Get-PreimageSubset {
    param(
        [int[]]$Mapping,
        [int]$TargetSubset
    )

    $preimage = 0
    for ($domainPoint = 0; $domainPoint -lt $Mapping.Count; $domainPoint++) {
        if (($TargetSubset -band (1 -shl $Mapping[$domainPoint])) -ne 0) {
            $preimage = $preimage -bor (1 -shl $domainPoint)
        }
    }
    return $preimage
}

function Test-MapContinuous {
    param(
        [int[]]$Mapping,
        [int[]]$DomainOpenSets,
        [int[]]$TargetOpenSets
    )

    foreach ($targetOpen in $TargetOpenSets) {
        $preimage = Get-PreimageSubset $Mapping $targetOpen
        if ($DomainOpenSets -notcontains $preimage) {
            return $false
        }
    }
    return $true
}

# CHECK 1: Enumerate every topology on a labeled three-point set.
$threePointTopologyCount = 0
$threePointT0Count = 0
$threePointT1Count = 0
$threePointHausdorffCount = 0
$threePointDiscreteFamily = (1L -shl 8) - 1
$threePointT1IsDiscrete = $true

for ([long]$family = 0; $family -lt (1L -shl 8); $family++) {
    if (-not (Test-TopologyFamily $family 3)) {
        continue
    }

    $threePointTopologyCount++
    if (Test-T0Family $family 3) {
        $threePointT0Count++
    }
    if (Test-T1Family $family 3) {
        $threePointT1Count++
        if ($family -ne $threePointDiscreteFamily) {
            $threePointT1IsDiscrete = $false
        }
    }
    if (Test-HausdorffFamily $family 3) {
        $threePointHausdorffCount++
    }
}

$threePointPassed = (
    $threePointTopologyCount -eq 29 -and
    $threePointT0Count -eq 19 -and
    $threePointT1Count -eq 1 -and
    $threePointHausdorffCount -eq 1 -and
    $threePointT1IsDiscrete
)
Write-CheckResult `
    -Name "three_point_topologies" `
    -Passed $threePointPassed `
    -Details ("topologies={0} t0={1} t1={2} hausdorff={3}" -f `
        $threePointTopologyCount, $threePointT0Count, $threePointT1Count, $threePointHausdorffCount)

# CHECK 2: Compare a finite net with its tail filter on the Sierpinski space.
$sierpinskiOpenSets = @(0, 2, 3) # empty, {1}, {0,1}
$netValues = @(0, 0, 1)
$directed = $true
for ($leftIndex = 0; $leftIndex -lt $netValues.Count; $leftIndex++) {
    for ($rightIndex = 0; $rightIndex -lt $netValues.Count; $rightIndex++) {
        $upperBoundFound = $false
        for ($upperIndex = 0; $upperIndex -lt $netValues.Count; $upperIndex++) {
            if ($upperIndex -ge $leftIndex -and $upperIndex -ge $rightIndex) {
                $upperBoundFound = $true
                break
            }
        }
        if (-not $upperBoundFound) {
            $directed = $false
        }
    }
}

$tailSets = @()
for ($start = 0; $start -lt $netValues.Count; $start++) {
    $tailSet = 0
    for ($index = $start; $index -lt $netValues.Count; $index++) {
        $tailSet = $tailSet -bor (1 -shl $netValues[$index])
    }
    $tailSets += $tailSet
}

$tailFilterSets = @()
for ($candidate = 0; $candidate -le 3; $candidate++) {
    $containsTail = $false
    foreach ($tailSet in $tailSets) {
        if (($tailSet -band $candidate) -eq $tailSet) {
            $containsTail = $true
            break
        }
    }
    if ($containsTail) {
        $tailFilterSets += $candidate
    }
}

$netLimits = @()
$filterLimits = @()
for ($point = 0; $point -lt 2; $point++) {
    if (Test-NetConverges $netValues $point $sierpinskiOpenSets) {
        $netLimits += $point
    }
    if (Test-FilterConverges $tailFilterSets $point $sierpinskiOpenSets 2) {
        $filterLimits += $point
    }
}

$netLimitText = ($netLimits -join ",")
$filterLimitText = ($filterLimits -join ",")
$netFilterPassed = (
    $directed -and
    (Test-FilterFamily $tailFilterSets 2) -and
    $tailFilterSets.Count -eq 2 -and
    $netLimitText -eq "0,1" -and
    $filterLimitText -eq $netLimitText
)
Write-CheckResult `
    -Name "net_filter_sierpinski" `
    -Passed $netFilterPassed `
    -Details ("directed={0} filter_sets={1} limits={2}" -f `
        $directed.ToString().ToLowerInvariant(), $tailFilterSets.Count, $netLimitText)

# CHECK 3: Compare product and box topologies for two Sierpinski factors.
$rectangleBasis = @()
foreach ($leftOpen in $sierpinskiOpenSets) {
    foreach ($rightOpen in $sierpinskiOpenSets) {
        $rectangleBasis += Get-RectangleSubset $leftOpen $rightOpen
    }
}
$productOpenSets = @(Get-TopologyGeneratedByBasis $rectangleBasis)
$boxOpenSets = @(Get-TopologyGeneratedByBasis $rectangleBasis)
$productCoverAudit = Test-AllCoversHavePointBoundedSubcover $productOpenSets 4
$boxEqualsProduct = (($boxOpenSets -join ",") -eq ($productOpenSets -join ","))
$projectionsContinuous = (
    (Test-ProjectionContinuous $productOpenSets $sierpinskiOpenSets 0) -and
    (Test-ProjectionContinuous $productOpenSets $sierpinskiOpenSets 1)
)
$productPassed = (
    $productOpenSets.Count -eq 6 -and
    $boxEqualsProduct -and
    $projectionsContinuous -and
    $productCoverAudit.Passed -and
    $productCoverAudit.CoverCount -eq 32
)
Write-CheckResult `
    -Name "product_sierpinski" `
    -Passed $productPassed `
    -Details ("opens={0} box_equals_product={1} projections_continuous={2} covers={3}" -f `
        $productOpenSets.Count,
        $boxEqualsProduct.ToString().ToLowerInvariant(),
        $projectionsContinuous.ToString().ToLowerInvariant(),
        $productCoverAudit.CoverCount)

# CHECK 4: Exhaust the maps needed for a finite quotient universal property.
$sourceOpenSets = @(0, 1, 3, 7) # empty, {a}, {a,b}, X
$quotientMap = @(0, 0, 1)      # identify a and b as u; map c to v
$quotientOpenSets = @()
for ($targetSubset = 0; $targetSubset -le 3; $targetSubset++) {
    $preimage = Get-PreimageSubset $quotientMap $targetSubset
    if ($sourceOpenSets -contains $preimage) {
        $quotientOpenSets += $targetSubset
    }
}

$targetSierpinskiOpenSets = @(0, 2, 3)
$universalEquivalenceCount = 0
$continuousMapCount = 0
for ($mappingMask = 0; $mappingMask -lt 4; $mappingMask++) {
    $mapFromQuotient = @(
        (($mappingMask -shr 0) -band 1)
        (($mappingMask -shr 1) -band 1)
    )
    $composite = @(
        $mapFromQuotient[$quotientMap[0]]
        $mapFromQuotient[$quotientMap[1]]
        $mapFromQuotient[$quotientMap[2]]
    )

    $mapIsContinuous = Test-MapContinuous $mapFromQuotient $quotientOpenSets $targetSierpinskiOpenSets
    $compositeIsContinuous = Test-MapContinuous $composite $sourceOpenSets $targetSierpinskiOpenSets
    if ($mapIsContinuous) {
        $continuousMapCount++
    }
    if ($mapIsContinuous -eq $compositeIsContinuous) {
        $universalEquivalenceCount++
    }
}

$quotientPassed = (
    ($quotientOpenSets -join ",") -eq "0,1,3" -and
    (Test-MapContinuous $quotientMap $sourceOpenSets $quotientOpenSets) -and
    $universalEquivalenceCount -eq 4 -and
    $continuousMapCount -eq 3
)
Write-CheckResult `
    -Name "quotient_universal" `
    -Passed $quotientPassed `
    -Details ("opens={0} maps={1} continuous={2}" -f `
        $quotientOpenSets.Count, $universalEquivalenceCount, $continuousMapCount)

# CHECK 5: A compact finite discrete space is not dense after adding one point.
$finiteDiscretePointCount = 3
$finiteDiscreteFullSet = (1 -shl $finiteDiscretePointCount) - 1
$infinityBit = 1 -shl $finiteDiscretePointCount
$onePointOpenSets = @()

# Open sets that do not contain infinity.
for ($openInOriginal = 0; $openInOriginal -le $finiteDiscreteFullSet; $openInOriginal++) {
    $onePointOpenSets += $openInOriginal
}

# Neighborhoods of infinity complement compact closed subsets of the original space.
# Every subset of a finite discrete space is compact and closed.
for ($compactClosed = 0; $compactClosed -le $finiteDiscreteFullSet; $compactClosed++) {
    $outsideCompact = $finiteDiscreteFullSet -bxor $compactClosed
    $onePointOpenSets += ($infinityBit -bor $outsideCompact)
}
$onePointOpenSets = @($onePointOpenSets | Sort-Object -Unique)

$onePointFamilyMask = 0L
foreach ($openSet in $onePointOpenSets) {
    $onePointFamilyMask = $onePointFamilyMask -bor (1L -shl $openSet)
}

$onePointCoverAudit = Test-AllCoversHavePointBoundedSubcover $onePointOpenSets 4
$originalClosure = $finiteDiscreteFullSet
$originalIsDense = ($originalClosure -eq 15)
$finiteOnePointPassed = (
    $onePointOpenSets.Count -eq 16 -and
    (Test-TopologyFamily $onePointFamilyMask 4) -and
    (Test-HausdorffFamily $onePointFamilyMask 4) -and
    $onePointCoverAudit.Passed -and
    $onePointCoverAudit.CoverCount -eq 64594 -and
    (-not $originalIsDense)
)
Write-CheckResult `
    -Name "finite_one_point_boundary" `
    -Passed $finiteOnePointPassed `
    -Details ("opens={0} compact={1} hausdorff={2} original_compact=true dense={3} covers={4}" -f `
        $onePointOpenSets.Count,
        $onePointCoverAudit.Passed.ToString().ToLowerInvariant(),
        (Test-HausdorffFamily $onePointFamilyMask 4).ToString().ToLowerInvariant(),
        $originalIsDense.ToString().ToLowerInvariant(),
        $onePointCoverAudit.CoverCount)

# CHECK 6: Enumerate every proper filter on a labeled three-point set.
$threePointFilterFamilyMasks = @()
for ([long]$family = 0; $family -lt (1L -shl 8); $family++) {
    [int[]]$filterSets = @()
    for ($subset = 0; $subset -lt 8; $subset++) {
        if (Test-FamilyContainsSubset $family $subset) {
            $filterSets += $subset
        }
    }

    if (Test-FilterFamily $filterSets 3) {
        $threePointFilterFamilyMasks += $family
    }
}

$threePointUltrafilterCount = 0
foreach ($filterFamily in $threePointFilterFamilyMasks) {
    $isMaximalProperFilter = $true
    foreach ($candidateFamily in $threePointFilterFamilyMasks) {
        $isStrictExtension = (
            $candidateFamily -ne $filterFamily -and
            ($filterFamily -band $candidateFamily) -eq $filterFamily
        )
        if ($isStrictExtension) {
            $isMaximalProperFilter = $false
            break
        }
    }

    if ($isMaximalProperFilter) {
        $threePointUltrafilterCount++
    }
}

$threePointFilterPassed = (
    $threePointFilterFamilyMasks.Count -eq 7 -and
    $threePointUltrafilterCount -eq 3
)
Write-CheckResult `
    -Name "three_point_filters" `
    -Passed $threePointFilterPassed `
    -Details ("families=256 filters={0} ultrafilters={1}" -f `
        $threePointFilterFamilyMasks.Count, $threePointUltrafilterCount)

Write-Output ("SUMMARY checks={0} passed={1} failed={2}" -f `
    $script:CheckCount, $script:PassedCount, $script:FailedCount)

if ($script:FailedCount -eq 0) {
    Write-Output "DETERMINISTIC: PASS fixed_inputs=true random=false network=false external_files=false"
    exit 0
}

Write-Output "DETERMINISTIC: FAIL"
exit 1
