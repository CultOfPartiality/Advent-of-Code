. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test2.txt"


#This works, but is much slower (~5s compared to 0.03s). Feels more "powershell" though

# function Solution_1 {
#     param ($Path)
#     $data = get-content $Path | % { $_.ToCharArray() }
#     #Repeatadly break the sequence up into longer chunks, and check for any overlaps between chunks that invalidate that length
#     $lengthToCheck = 0
#     while($true){
#         $lengthToCheck++
#         $groups = Split-Array -Array $data -GroupSize $lengthToCheck
#         $valid = $true
#         for ($i = 0; $i -lt $lengthToCheck; $i++) {
#             $requiredLetters = ($groups | %{$_[$i]} | group).Name
#             if($requiredLetters.count -gt 2) {$valid=$false;break}
#             #Turns out the below is actually never hit?
#             if($requiredLetters -notcontains [char]"?"){$valid=$false;break}
#         }
#         if($valid){break}
#     }
#     $lengthToCheck
# }

function Solution {
    param ($Path)

    $data = get-content $Path | % { $_.ToCharArray() }

    #Repeatadly break the sequence up into longer chunks, and check for any overlaps between chunks that invalidate that length
    #Imagine stacking those chunks up on top of each other, and looking down the columns. If a column has 2 different letters
    #that have to be there, then that chunking is invalid. Question marks don't matter
    #
    #   v ? ? | v | ? v ? b
    #   ? ? b | v | ? g ? ? 
    #   ? ? ? | g | ? ? o ?
    #   ? ? ? | ? | b ? o b
    #
    #We do this by keeping a char in reserve for each column in the chunks, initially "?", but solidifys to a char once we hit
    #one. If we find another defined character that's different, the column is invalid
    $lengthToCheck = 0
    while($true){
        $lengthToCheck++

        $index = 0
        $valid=$true
        
        for ($startIndex = 0; $startIndex -lt $lengthToCheck; $startIndex++) {    
            $char = [char]"?"
            for ($index = $startIndex; $index -lt $data.Count; $index+=$lengthToCheck) {
                if($data[$index] -ne "?"){
                    if($char -eq "?"){$char = $data[$index]}
                    elseif($char -ne $data[$index]){
                        $valid=$false
                        break
                    }
                }
            }
            if(!$valid){break}
        }    
        if($valid){break}
    }
    $lengthToCheck

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2.txt" 16
# $measuredTime = measure-command { $result = Solution_1 "$PSScriptRoot\input.txt" }
# Write-Host "Part 2 (version 1): $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2 (version 2): $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
