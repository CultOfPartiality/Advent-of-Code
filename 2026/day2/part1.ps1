. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
    param ($Path)

    $instructions = (get-content $Path).ToCharArray()
    $ordering = "roygbv".ToCharArray()

    $currentIndex = 0
    $total = 0
    
    foreach ($next in $instructions) {
        $nextIndex = $ordering.IndexOf($next)
        $step = $nextIndex -eq $currentIndex ? 6 : (6 + $nextIndex - $currentIndex) % 6
        $total += $step
        # write-host "Stepping from $($ordering[$currentIndex]) to $next takes $step steps"
        $currentIndex = $nextIndex
    }
    $total
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 16
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

