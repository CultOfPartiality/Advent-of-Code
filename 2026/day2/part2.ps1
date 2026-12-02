. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test2.txt"

function Solution {
    param ($Path)

    $instructions = (get-content $Path).ToCharArray()
    $ordering = "roygbv".ToCharArray()

    $location = [char]"r"
    $total = 0

    $instructionsRemaining = @{}
    $instructions | %{$instructionsRemaining[$_]++}
    for ($i = 0; $i -lt $instructions.Count; $i++) {
        $possibleJumps = $instructionsRemaining.Keys | %{
            if($instructionsRemaining[$_] -eq 0){return}
            [PSCustomObject]@{
                next = $_
                dist = $_ -eq $location ? 6 : (6 + $ordering.IndexOf($_) - $ordering.IndexOf($location)) % 6
            }
        }
        $best = $possibleJumps | sort dist -Descending | select -first 1
        $total += $best.dist
        $instructionsRemaining[$best.next]--
        $location = $best.next
    }
    $total
   
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2.txt" 32
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test3.txt" 33
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test4.txt" 55
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test5.txt" 103
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
