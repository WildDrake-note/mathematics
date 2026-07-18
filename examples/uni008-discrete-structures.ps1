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

function Get-NormalizedRemainder {
    param(
        [long]$Value,
        [long]$Modulus
    )

    if ($Modulus -le 0) {
        throw 'The modulus must be positive.'
    }

    return (($Value % $Modulus) + $Modulus) % $Modulus
}

function Get-ExtendedGcd {
    param(
        [long]$A,
        [long]$B
    )

    if ($A -lt 0 -or $B -lt 0) {
        throw 'Extended Euclid expects nonnegative inputs in this example.'
    }

    $oldR = $A
    $r = $B
    $oldS = [long]1
    $s = [long]0
    $oldT = [long]0
    $t = [long]1

    while ($r -ne 0) {
        $quotient = [long][Math]::Truncate($oldR / $r)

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
        Gcd = $oldR
        X = $oldS
        Y = $oldT
    }
}

function Get-ModularInverse {
    param(
        [long]$Value,
        [long]$Modulus
    )

    $normalized = Get-NormalizedRemainder -Value $Value -Modulus $Modulus
    $result = Get-ExtendedGcd -A $normalized -B $Modulus
    if ($result.Gcd -ne 1) {
        throw ('{0} has no inverse modulo {1}.' -f $Value, $Modulus)
    }

    return Get-NormalizedRemainder -Value $result.X -Modulus $Modulus
}

function Get-CrtSolution {
    param(
        [long[]]$Residues,
        [long[]]$Moduli
    )

    if ($Residues.Count -eq 0 -or $Residues.Count -ne $Moduli.Count) {
        throw 'CRT residues and moduli must have the same positive length.'
    }

    $solution = [long]0
    $combinedModulus = [long]1

    for ($i = 0; $i -lt $Residues.Count; $i++) {
        $modulus = $Moduli[$i]
        if ($modulus -le 1) {
            throw 'Each CRT modulus must exceed 1.'
        }

        $inverse = Get-ModularInverse `
            -Value (Get-NormalizedRemainder -Value $combinedModulus -Modulus $modulus) `
            -Modulus $modulus
        $difference = Get-NormalizedRemainder `
            -Value ($Residues[$i] - $solution) `
            -Modulus $modulus
        $step = Get-NormalizedRemainder `
            -Value ($difference * $inverse) `
            -Modulus $modulus

        $solution += $combinedModulus * $step
        $combinedModulus *= $modulus
        $solution = Get-NormalizedRemainder `
            -Value $solution `
            -Modulus $combinedModulus
    }

    return [pscustomobject]@{
        Solution = $solution
        Modulus = $combinedModulus
    }
}

function Get-FastModularPower {
    param(
        [long]$Base,
        [long]$Exponent,
        [long]$Modulus
    )

    if ($Exponent -lt 0) {
        throw 'The exponent must be nonnegative.'
    }
    if ($Modulus -le 0) {
        throw 'The modulus must be positive.'
    }

    $result = [long](1 % $Modulus)
    $factor = Get-NormalizedRemainder -Value $Base -Modulus $Modulus
    $remaining = $Exponent
    $products = 0
    $squarings = 0

    while ($remaining -gt 0) {
        if (($remaining -band 1) -eq 1) {
            $result = ($result * $factor) % $Modulus
            $products++
        }

        $remaining = $remaining -shr 1
        if ($remaining -gt 0) {
            $factor = ($factor * $factor) % $Modulus
            $squarings++
        }
    }

    return [pscustomobject]@{
        Result = $result
        Products = $products
        Squarings = $squarings
    }
}

function Get-NaiveModularPower {
    param(
        [long]$Base,
        [long]$Exponent,
        [long]$Modulus
    )

    $result = [long](1 % $Modulus)
    $factor = Get-NormalizedRemainder -Value $Base -Modulus $Modulus
    for ($i = [long]0; $i -lt $Exponent; $i++) {
        $result = ($result * $factor) % $Modulus
    }
    return $result
}

function Get-Primes {
    param([int]$Limit)

    if ($Limit -lt 2) {
        return @()
    }

    $isPrime = [bool[]]::new($Limit + 1)
    for ($i = 2; $i -le $Limit; $i++) {
        $isPrime[$i] = $true
    }

    for ($p = 2; $p * $p -le $Limit; $p++) {
        if (-not $isPrime[$p]) {
            continue
        }
        for ($multiple = $p * $p; $multiple -le $Limit; $multiple += $p) {
            $isPrime[$multiple] = $false
        }
    }

    $primes = [System.Collections.Generic.List[int]]::new()
    for ($i = 2; $i -le $Limit; $i++) {
        if ($isPrime[$i]) {
            [void]$primes.Add($i)
        }
    }
    return $primes.ToArray()
}

function Multiply-Polynomials {
    param(
        [long[]]$Left,
        [long[]]$Right
    )

    $result = [long[]]::new($Left.Count + $Right.Count - 1)
    for ($i = 0; $i -lt $Left.Count; $i++) {
        for ($j = 0; $j -lt $Right.Count; $j++) {
            $result[$i + $j] += $Left[$i] * $Right[$j]
        }
    }
    return $result
}

function Get-Binomial {
    param(
        [int]$N,
        [int]$K
    )

    if ($K -lt 0 -or $K -gt $N) {
        return [long]0
    }

    $effectiveK = [Math]::Min($K, $N - $K)
    $result = [long]1
    for ($i = 1; $i -le $effectiveK; $i++) {
        $result = [long](($result * ($N - $i + 1)) / $i)
    }
    return $result
}

function Get-BoundedCompositionCount {
    param(
        [int]$VariableCount,
        [int]$MaximumPart,
        [int]$Total
    )

    $count = [long]0
    $shift = $MaximumPart + 1
    $maximumExcludedVariables = [Math]::Floor($Total / $shift)

    for ($j = 0; $j -le $maximumExcludedVariables; $j++) {
        $remaining = $Total - $j * $shift
        $term = (Get-Binomial -N $VariableCount -K $j) *
            (Get-Binomial -N ($remaining + $VariableCount - 1) -K ($VariableCount - 1))
        if (($j % 2) -eq 0) {
            $count += $term
        }
        else {
            $count -= $term
        }
    }
    return $count
}

function Get-PruferEdges {
    param([int[]]$Sequence)

    $vertexCount = $Sequence.Count + 2
    $degree = [int[]]::new($vertexCount + 1)
    for ($vertex = 1; $vertex -le $vertexCount; $vertex++) {
        $degree[$vertex] = 1
    }
    foreach ($vertex in $Sequence) {
        if ($vertex -lt 1 -or $vertex -gt $vertexCount) {
            throw 'A Prüfer symbol is outside the vertex set.'
        }
        $degree[$vertex]++
    }

    $edges = [System.Collections.Generic.List[object]]::new()
    foreach ($symbol in $Sequence) {
        $leaf = 0
        for ($vertex = 1; $vertex -le $vertexCount; $vertex++) {
            if ($degree[$vertex] -eq 1) {
                $leaf = $vertex
                break
            }
        }
        if ($leaf -eq 0) {
            throw 'No leaf was available while decoding the Prüfer sequence.'
        }

        [void]$edges.Add([pscustomobject]@{
            U = $leaf
            V = $symbol
        })
        $degree[$leaf]--
        $degree[$symbol]--
    }

    $remainingVertices = @(
        for ($vertex = 1; $vertex -le $vertexCount; $vertex++) {
            if ($degree[$vertex] -eq 1) {
                $vertex
            }
        }
    )
    if ($remainingVertices.Count -ne 2) {
        throw 'Prüfer decoding did not finish with two leaves.'
    }

    [void]$edges.Add([pscustomobject]@{
        U = $remainingVertices[0]
        V = $remainingVertices[1]
    })
    return $edges.ToArray()
}

function Get-CanonicalEdgeKey {
    param([object[]]$Edges)

    $edgeLabels = @(
        foreach ($edge in $Edges) {
            $lower = [Math]::Min($edge.U, $edge.V)
            $upper = [Math]::Max($edge.U, $edge.V)
            '{0}-{1}' -f $lower, $upper
        }
    )
    return (($edgeLabels | Sort-Object) -join ',')
}

function Get-MaxFlow {
    param(
        [long[,]]$Capacity,
        [int]$Source,
        [int]$Sink
    )

    $vertexCount = $Capacity.GetLength(0)
    if ($vertexCount -ne $Capacity.GetLength(1)) {
        throw 'The capacity matrix must be square.'
    }

    $residual = [long[,]]$Capacity.Clone()
    $netFlow = [long[,]]::new($vertexCount, $vertexCount)
    $augmentations = [System.Collections.Generic.List[long]]::new()
    $flowValue = [long]0

    while ($true) {
        $parent = [int[]]::new($vertexCount)
        for ($i = 0; $i -lt $vertexCount; $i++) {
            $parent[$i] = -1
        }
        $parent[$Source] = $Source

        $queue = [System.Collections.Generic.Queue[int]]::new()
        $queue.Enqueue($Source)

        while ($queue.Count -gt 0 -and $parent[$Sink] -eq -1) {
            $u = $queue.Dequeue()
            for ($v = 0; $v -lt $vertexCount; $v++) {
                if ($parent[$v] -eq -1 -and $residual[$u, $v] -gt 0) {
                    $parent[$v] = $u
                    $queue.Enqueue($v)
                }
            }
        }

        if ($parent[$Sink] -eq -1) {
            break
        }

        $bottleneck = [long]::MaxValue
        $v = $Sink
        while ($v -ne $Source) {
            $u = $parent[$v]
            $candidate = $residual[$u, $v]
            if ($candidate -lt $bottleneck) {
                $bottleneck = $candidate
            }
            $v = $u
        }

        $v = $Sink
        while ($v -ne $Source) {
            $u = $parent[$v]
            $residual[$u, $v] -= $bottleneck
            $residual[$v, $u] += $bottleneck
            $netFlow[$u, $v] += $bottleneck
            $netFlow[$v, $u] -= $bottleneck
            $v = $u
        }

        $flowValue += $bottleneck
        [void]$augmentations.Add($bottleneck)
    }

    $reachable = [bool[]]::new($vertexCount)
    $reachable[$Source] = $true
    $queue = [System.Collections.Generic.Queue[int]]::new()
    $queue.Enqueue($Source)
    while ($queue.Count -gt 0) {
        $u = $queue.Dequeue()
        for ($v = 0; $v -lt $vertexCount; $v++) {
            if (-not $reachable[$v] -and $residual[$u, $v] -gt 0) {
                $reachable[$v] = $true
                $queue.Enqueue($v)
            }
        }
    }

    $cutCapacity = [long]0
    for ($u = 0; $u -lt $vertexCount; $u++) {
        if (-not $reachable[$u]) {
            continue
        }
        for ($v = 0; $v -lt $vertexCount; $v++) {
            if (-not $reachable[$v]) {
                $cutCapacity += $Capacity[$u, $v]
            }
        }
    }

    return [pscustomobject]@{
        Value = $flowValue
        Residual = $residual
        NetFlow = $netFlow
        Augmentations = $augmentations.ToArray()
        Reachable = $reachable
        CutCapacity = $cutCapacity
    }
}

$extended = Get-ExtendedGcd -A 240 -B 46
Assert-Equal -Actual $extended.Gcd -Expected 2 -Label 'gcd(240,46)'
Assert-Equal -Actual $extended.X -Expected (-9) -Label 'Bézout coefficient for 240'
Assert-Equal -Actual $extended.Y -Expected 47 -Label 'Bézout coefficient for 46'
Assert-Equal `
    -Actual (240 * $extended.X + 46 * $extended.Y) `
    -Expected 2 `
    -Label 'Bézout identity'

$crtResidues = [long[]](2, 3, 2)
$crtModuli = [long[]](3, 5, 7)
$crt = Get-CrtSolution -Residues $crtResidues -Moduli $crtModuli
Assert-Equal -Actual $crt.Solution -Expected 23 -Label 'CRT representative'
Assert-Equal -Actual $crt.Modulus -Expected 105 -Label 'CRT combined modulus'
for ($i = 0; $i -lt $crtResidues.Count; $i++) {
    Assert-Equal `
        -Actual (Get-NormalizedRemainder -Value $crt.Solution -Modulus $crtModuli[$i]) `
        -Expected $crtResidues[$i] `
        -Label ('CRT congruence {0}' -f $i)
}

$fastPower = Get-FastModularPower -Base 7 -Exponent 560 -Modulus 561
$naivePower = Get-NaiveModularPower -Base 7 -Exponent 560 -Modulus 561
Assert-Equal -Actual $fastPower.Result -Expected 1 -Label '7^560 modulo 561'
Assert-Equal -Actual $fastPower.Result -Expected $naivePower -Label 'fast and naive modular powers'
Assert-Equal -Actual $fastPower.Products -Expected 3 -Label 'binary product count'
Assert-Equal -Actual $fastPower.Squarings -Expected 9 -Label 'binary squaring count'

$primes = [int[]](Get-Primes -Limit 50)
$expectedPrimes = [int[]](2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47)
$primeList = $primes -join ','
$expectedPrimeList = $expectedPrimes -join ','
$primeSum = [long](($primes | Measure-Object -Sum).Sum)
Assert-Equal -Actual $primeList -Expected $expectedPrimeList -Label 'sieve prime list'
Assert-Equal -Actual $primes.Count -Expected 15 -Label 'prime count through 50'
Assert-Equal -Actual $primeSum -Expected 328 -Label 'prime sum through 50'

$coefficients = [long[]](1)
$factor = [long[]](1, 1, 1)
for ($power = 0; $power -lt 5; $power++) {
    $coefficients = [long[]](Multiply-Polynomials -Left $coefficients -Right $factor)
}
$generatingCoefficient = $coefficients[7]
$inclusionExclusionCoefficient = Get-BoundedCompositionCount `
    -VariableCount 5 `
    -MaximumPart 2 `
    -Total 7
$coefficientSum = [long](($coefficients | Measure-Object -Sum).Sum)
Assert-Equal -Actual $generatingCoefficient -Expected 30 -Label 'generating-function coefficient'
Assert-Equal `
    -Actual $inclusionExclusionCoefficient `
    -Expected $generatingCoefficient `
    -Label 'inclusion-exclusion coefficient'
Assert-Equal -Actual $coefficientSum -Expected 243 -Label 'coefficient sum at x=1'
for ($i = 0; $i -lt $coefficients.Count; $i++) {
    Assert-Equal `
        -Actual $coefficients[$i] `
        -Expected $coefficients[$coefficients.Count - 1 - $i] `
        -Label ('palindromic coefficient {0}' -f $i)
}

$treeKeys = [System.Collections.Generic.HashSet[string]]::new()
$sequenceCount = 0
for ($first = 1; $first -le 4; $first++) {
    for ($second = 1; $second -le 4; $second++) {
        $edges = [object[]](Get-PruferEdges -Sequence ([int[]]($first, $second)))
        Assert-Equal -Actual $edges.Count -Expected 3 -Label 'tree edge count'
        [void]$treeKeys.Add((Get-CanonicalEdgeKey -Edges $edges))
        $sequenceCount++
    }
}
$sampleEdges = [object[]](Get-PruferEdges -Sequence ([int[]](4, 4)))
$sampleEdgeKey = Get-CanonicalEdgeKey -Edges $sampleEdges
$sampleDegrees = [int[]]::new(5)
foreach ($edge in $sampleEdges) {
    $sampleDegrees[$edge.U]++
    $sampleDegrees[$edge.V]++
}
$sampleDegreeSum = ($sampleDegrees | Measure-Object -Sum).Sum
Assert-Equal -Actual $sequenceCount -Expected 16 -Label 'Prüfer sequence count'
Assert-Equal -Actual $treeKeys.Count -Expected 16 -Label 'distinct labeled tree count'
Assert-Equal -Actual $sampleEdgeKey -Expected '1-4,2-4,3-4' -Label 'Prüfer sample tree'
Assert-Equal -Actual $sampleDegrees[4] -Expected 3 -Label 'Prüfer degree formula'
Assert-Equal -Actual $sampleDegreeSum -Expected 6 -Label 'handshake lemma on sample tree'

$capacity = [long[,]]::new(6, 6)
$capacity[0, 1] = 16
$capacity[0, 2] = 13
$capacity[1, 2] = 10
$capacity[2, 1] = 4
$capacity[1, 3] = 12
$capacity[3, 2] = 9
$capacity[2, 4] = 14
$capacity[4, 3] = 7
$capacity[3, 5] = 20
$capacity[4, 5] = 4

$maxFlow = Get-MaxFlow -Capacity $capacity -Source 0 -Sink 5
Assert-Equal -Actual $maxFlow.Value -Expected 23 -Label 'maximum flow value'
Assert-Equal -Actual $maxFlow.CutCapacity -Expected 23 -Label 'minimum cut capacity'
Assert-Equal -Actual ($maxFlow.Augmentations -join ',') -Expected '12,4,7' -Label 'Edmonds-Karp augmentations'

for ($u = 0; $u -lt 6; $u++) {
    $netOutflow = [long]0
    for ($v = 0; $v -lt 6; $v++) {
        Assert-True `
            -Condition ($maxFlow.NetFlow[$u, $v] -le $capacity[$u, $v]) `
            -Label ('upper capacity bound {0}->{1}' -f $u, $v)
        Assert-True `
            -Condition ($maxFlow.NetFlow[$u, $v] -ge -$capacity[$v, $u]) `
            -Label ('lower capacity bound {0}->{1}' -f $u, $v)
        $netOutflow += $maxFlow.NetFlow[$u, $v]
    }

    if ($u -eq 0) {
        Assert-Equal -Actual $netOutflow -Expected 23 -Label 'source net outflow'
    }
    elseif ($u -eq 5) {
        Assert-Equal -Actual $netOutflow -Expected (-23) -Label 'sink net outflow'
    }
    else {
        Assert-Equal -Actual $netOutflow -Expected 0 -Label ('flow conservation at {0}' -f $u)
    }
}

$labels = [string[]]('s', 'a', 'b', 'c', 'd', 't')
$sourceSide = @(
    for ($i = 0; $i -lt $labels.Count; $i++) {
        if ($maxFlow.Reachable[$i]) {
            $labels[$i]
        }
    }
)
$sinkSide = @(
    for ($i = 0; $i -lt $labels.Count; $i++) {
        if (-not $maxFlow.Reachable[$i]) {
            $labels[$i]
        }
    }
)
Assert-Equal -Actual ($sourceSide -join ',') -Expected 's,a,b,d' -Label 'minimum-cut source side'
Assert-Equal -Actual ($sinkSide -join ',') -Expected 'c,t' -Label 'minimum-cut sink side'

Write-Output (
    'extended Euclid: gcd(240,46)={0}, bezout=({1},{2}), check={3}' -f
    $extended.Gcd,
    $extended.X,
    $extended.Y,
    (240 * $extended.X + 46 * $extended.Y)
)
Write-Output (
    'CRT: x={0} mod {1} for [2 mod 3, 3 mod 5, 2 mod 7]' -f
    $crt.Solution,
    $crt.Modulus
)
Write-Output (
    'fast modular power: 7^560 mod 561={0}, products={1}, squarings={2}' -f
    $fastPower.Result,
    $fastPower.Products,
    $fastPower.Squarings
)
Write-Output (
    'sieve to 50: count={0}, sum={1}, primes={2}' -f
    $primes.Count,
    $primeSum,
    $primeList
)
Write-Output (
    'generating function: [x^7](1+x+x^2)^5={0}, inclusion_exclusion={1}, coefficient_sum={2}' -f
    $generatingCoefficient,
    $inclusionExclusionCoefficient,
    $coefficientSum
)
Write-Output (
    'Prufer n=4: sequences={0}, distinct_trees={1}, cayley=16' -f
    $sequenceCount,
    $treeKeys.Count
)
Write-Output (
    'Prufer sample [4,4]: edges={0}, degree_sum={1}=2|E|' -f
    $sampleEdgeKey,
    $sampleDegreeSum
)
Write-Output (
    'max flow: value={0}, augmentations={1}, min_cut_capacity={2}' -f
    $maxFlow.Value,
    ($maxFlow.Augmentations -join ','),
    $maxFlow.CutCapacity
)
Write-Output (
    'min cut: source_side={0}; sink_side={1}' -f
    ($sourceSide -join ','),
    ($sinkSide -join ',')
)
