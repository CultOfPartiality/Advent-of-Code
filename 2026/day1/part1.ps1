. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
   param ($Path)

    get-content $Path | group | sort Count -Descending | select -first 3 | %{[int]$_.Name} | Multiply-Array

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 186276
$measuredTime = measure-command {$result = Solution "$PSScriptRoot\input.txt"}
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

