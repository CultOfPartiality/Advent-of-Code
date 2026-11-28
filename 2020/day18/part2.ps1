. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test6.txt"

function Solution {
	param ($Path)

	$data = get-content $Path
	function find-deepest {
		param($eq)
		if ($eq -notcontains "(") {
			return -1, -1
		}

		$openParen = $eq.indexof("(")
		$closeParen = -1
		for ($i = $openParen + 1; $i -lt $eq.Count; $i++) {
			switch ($eq[$i]) {
				"(" {
					$openParen = $i
					$closeParen = -1
				}
				")" {
					$closeParen = $i
					return ($openParen, $closeParen)
				}
			}
		}
		write-error "Oh no"
		exit
	}

	function solve-flat {
		param($eq)

		for ($i = 0; $i -lt $eq.Count; $i+=2) {
			$eq[$i] = [int]$eq[$i]
		}
		
		while($eq -contains "+"){
			$plus = $eq.indexof("+")
			$eq[$plus-1] += $eq[$plus+1]
			$eq.RemoveRange($plus,2)
		}
		while($eq -contains "*"){
			$mul = $eq.indexof("*")
			$eq[$mul-1] *= $eq[$mul+1]
			$eq.RemoveRange($mul,2)
		}
		return $eq[0]
	}


	$total = 0
	foreach ($line in $data) {
		[System.Collections.ArrayList]$ops = $line -replace "\(", "( " -replace "\)", " )" -split " "

		while ($true) {
			$parens = find-deepest($ops)
			if ($parens[0] -eq -1) { break }
			$chunk = solve-flat ($ops.GetRange($parens[0]+1,$parens[1] - $parens[0] -1))
			$ops.RemoveAt($parens[0]+2)
			$ops.RemoveAt($parens[0])
		}
		$total += solve-flat $ops
	}
	$total
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 231
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2.txt" 51
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test3.txt" 46
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test4.txt" 1445
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test5.txt" 669060
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test6.txt" 23340
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

