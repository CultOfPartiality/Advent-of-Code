. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

#
# This is awful brute-force. Part 2 is much cleaner, and I could backdate it, but this
# might be a good example for bredth-first searches in future? Or I'm just too lazy. Probably too lazy
#

function Solution {
    param ($Path)

    $data = get-content $Path | % { , $_.ToCharArray() }
    $options = "roygbv".ToCharArray()

    function Compare-Seqences {
        param($a, $b)

        #Extend b to the same size as a #TODO optimise, this is dumb
        while ($b.Length -lt $a.Length) {
            $b += $b
        }
        $b = $b.Substring(0, $a.Length)

        for ($i = 0; $i -lt $a.Length; $i++) {
            if ($a[$i] -eq "?") { continue }
            if ($a[$i] -ne $b[$i]) { return $false }
        }
        return $true
    }

    $data | % {
        $originalSequence = $_
        $originalString = $_ -join ""
        [array]$grouped = $_ | group
        # Only one char type
        if ($grouped.Count -eq 1) { return 1 }
        # Once char type, and all the rest are "?"
        if ($grouped.Count -eq 2 -and $grouped.Name -contains "?") { return 1 }


        $searchSpace = [System.Collections.Queue]::new()

        if ($originalSequence[0] -ne "?") {
            $searchSpace.Enqueue($originalSequence[0])
        }
        else {
            $options | % { $searchSpace.Enqueue($_) }
        }

        while ($searchSpace.Count) {
            $currentSequence = $searchSpace.Dequeue()
            $nextIndex = $currentSequence.Length

            $currentSequences = @()

            if ($originalSequence[$nextIndex] -ne "?") {
                [array]$currentSequences = ($currentSequence + $originalSequence[$nextIndex])
            }
            else {
                $options | % { $currentSequences += ($currentSequence + $_) }
            }

            foreach ($new in $currentSequences) {
                if (Compare-Seqences $originalString $new) {
                    # write-host "$originalString = $($new.length) ($($new))"
                    return $new.length
                }
                else {
                    $searchSpace.Enqueue($new)
                }
            }
        }
        write-host "Error!!!"
        exit
    
    } | Sum-Array

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 16
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

