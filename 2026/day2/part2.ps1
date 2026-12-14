. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test2.txt"

function Solution {
    param ($Path)

    $instructions = (get-content $Path).ToCharArray()
    $ordering = "roygbv".ToCharArray()

    $location = 0 # The index of "r"
    $total = 0

    $instructionsRemaining = @(0)*6
    $instructions | %{$instructionsRemaining[$ordering.IndexOf($_)]++}
    for ($i = 0; $i -lt $instructions.Count; $i++) {
        
        $bestJumpIndex = $location
        while($instructionsRemaining[$bestJumpIndex] -eq 0){
            $bestJumpIndex = ($bestJumpIndex + 5) % 6
        }
        $instructionsRemaining[$bestJumpIndex]--

        if($bestJumpIndex -eq $location){$total+=6}
        else{
            $total += (6 + $bestJumpIndex - $location) % 6
            $location = $bestJumpIndex
        }
    }
    $total
   
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2.txt" 32
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test3.txt" 33
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test4.txt" 55
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test5.txt" 103
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
