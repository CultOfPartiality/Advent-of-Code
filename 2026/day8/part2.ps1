. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
    param ($Path)

    $raw = get-content $Path
    $seed = $raw[0].trimstart("Seed: ")
    $start = [int]$raw[1].trimstart("Password start: ")
    $start += 100000000000000
    $length = [int]$raw[2].trimstart("Password length: ")


    $n = 0
    while ($seed.Length -lt ($start + $length)) {
        $n++
        $newBit = $seed.Substring(($n - 1), $n).ToCharArray()

        [array]::Reverse($newBit)

        $seed += ($newBit -join "")
    }

    $seed.Substring(($start - 1), $length)
   
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" "edebcaac"
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

