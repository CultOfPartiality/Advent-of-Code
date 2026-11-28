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
		$total = [int]$eq[0]

		for ($i = 1; $i -lt $eq.Count; $i += 2) {
			$val = [int]$eq[$i + 1]
			$total = ($eq[$i] -eq "*") ? $total * $val : $total + $val
		}
		return $total
	}


	$total = 0
	foreach ($line in $data) {
		[System.Collections.ArrayList]$ops = $line -replace "\(", "( " -replace "\)", " )" -split " "

		while ($true) {
			$parens = find-deepest($ops)
			if ($parens[0] -eq -1) { break }
			$chunk = solve-flat @($ops[($parens[0] + 1)..($parens[1] - 1)])
			$ops.RemoveRange($parens[0], $parens[1] - $parens[0] + 1)
			$ops.Insert($parens[0], $chunk)
		}
		$total += solve-flat $ops
	}
	$total
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 71
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2.txt" 51
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test3.txt" 26
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test4.txt" 437
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test5.txt" 12240
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test6.txt" 13632
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

