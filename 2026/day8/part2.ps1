. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
    param ($Path)

    $raw = get-content $Path
    $seed = $raw[0].trimstart("Seed: ")
    $start = ([int]$raw[1].trimstart("Password start: ")) + 100000000000000
    $length = [int]$raw[2].trimstart("Password length: ")
    
    function CameFrom {
        param($index) #0,1,2,so on
    
        #We're seeking the original index in the seed. If we're already there, return
        if ($index -lt $seed.Length) { return $index }

        # Start by finding the round N that generated this index. This uses the fact that the:
        #
        #   Len(Seed) + Sum(1..N) >= Len(Password after N rounds)
        #
        # Working it a bit:
        #
        #   Len(Seed) + N(N+1)/2 >= Len(P(N))
        #   N(N+1) + 2*Len(Seed) >= 2*Len(P(N))
        #   N² + N + 2*Len(Seed) - 2*Len(P(N)) = 0 #At this point abandon the inequality, we'll ceil later
        #
        # Throw at the quadratic formula, round up, and you've got the round N that generated that index
        $n = quadratic-formula 1 1 (2 * $seed.Length - 2 * ($index + 1)) | ? { $_ -gt 0 } | % { [math]::Ceiling($_) }
    
        # The start index of this round N
        $nRangeStartIndex = $seed.Length + (sum_1toN ($n - 1))
    
        # Find where in that round our desired index lives
        $offsetIndex = $index - $nRangeStartIndex

        # We need to reverse this inside N, to match the reversing the seed building algorithm does
        $reveresedOffsetIndex = $n - $offsetIndex - 1
    
        # Then jump to where the character for generating this round N started, offset by the above, and recurse until we're
        # back inside the original seed
        $nextIndex = $n + $reveresedOffsetIndex - 1
        return CameFrom $nextIndex
    }

    $result = ""
    for ($i = $start; $i -lt $start + $length; $i++) {
        $result += $seed[(CameFrom ($i - 1))]
    }
    $result
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" "edebcaac"
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

