. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test6.txt"

#function Solution {
#    param ($Path)

$data = get-content $Path

foreach($line in $data){
	$ops = $line -replace "\(","( "  -replace "\)"," )" -split " "
}

function parse-recurse{
	param($equationLeft)

	
}

   
#}
#Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 71
#Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2.txt" 51
#Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test3.txt" 26
#Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test4.txt" 437
#Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test5.txt" 12240
#Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test6.txt" 13632
#$measuredTime = measure-command {$result = Solution "$PSScriptRoot\input.txt"}
#Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

