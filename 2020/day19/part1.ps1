. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
	param ($Path)

	$rawrules, $codes = (get-content $Path -Raw) -split ([Environment]::NewLine * 2)

	$rules = @{}
	foreach ($rule in ($rawrules -split [Environment]::NewLine)) {
		[int]$num, $struct = $rule -split ": "
		if ($struct -match "`"") {
			$rules[$num] = $struct[1]
			continue
		}
		$options = [Regex]::Replace($struct, '(\d+)', '{$1}') -replace " ", ""
		$rules[$num] = "($options)"
	}

	# Naive: Lets build an awful regex pattern
	$pattern = "^" + $rules[0] + "$"
	while ($pattern -match "{|}") {
		$match = [regex]::Match($pattern, "\{(\d+)\}")
		[int]$group = $match.Groups[1].value
		$pattern = $pattern.Replace("{$group}", $rules[$group])
	}
	write-host "Pattern: $pattern"

	($codes -split [Environment]::NewLine | ? { [regex]::Match($_, $pattern).Success }).Count

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 2
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

