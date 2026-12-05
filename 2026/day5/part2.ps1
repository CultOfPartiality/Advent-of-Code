. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
	param ($Path)

	# Parse the buttons up front, to reduce to operations needed to be performed in the search space
	$buttons = (get-content $Path) -split " " | % {
		$test = $_.TrimStart("[").TrimEnd("]")
		
		switch ($test) {
			"bksp" {
				$op = 0
				$val = $null
			}
			"oct" {
				$op = 1
				$val = $null
			}
			{ $_.Length -eq 1 } {
				$op = 2
				$val = [int]$_
			}
			{ $_ -match "\*" } {
				$op = 3
				$val = [int]$_.TrimStart("\*")
			}
			{ $_ -match "/" } {
				$op = 4
				$val = [int]$_.TrimStart("/")
			}
			{ $_ -match "->" } {
				$op = 5
				$val = ($_ -split "->")
			}
			Default {
				throw "Non-defined button type -> $_"
			}
		}
		[PSCustomObject]@{
			op  = $op
			val = $val
		}
	}


	# Record all the values we know how to get to already, and load up the search space with
	# each button press, starting from 0
	$values = @{0 = 1 }
	$searchSpace = [System.Collections.Queue]::new()

	foreach ($button in $buttons) {
		$searchSpace.Enqueue(
			[pscustomobject]@{
				currentValue = 0
				nextButton   = $button
			}
		)	
	}

	while ($searchSpace.count) {

		$state = $searchSpace.Dequeue()
		switch ($state.nextButton.Op) {
			0 { [int]$state.currentValue = [math]::Truncate($state.currentValue / 10) }
			1 { [int]$state.currentValue = [int]([convert]::ToString($state.currentValue, 8)) }
			2 { [int]$state.currentValue = $state.currentValue * 10 + $state.nextButton.val }
			3 { [int]$state.currentValue *= $state.nextButton.val }
			4 { [int]$state.currentValue = [int][math]::Floor($state.currentValue / $state.nextButton.val) }
			5 {
				$a, $b = $state.nextButton.val
				[int]$state.currentValue = [int]("$($state.currentValue)" -replace $a, $b)
			}
		}

		# If the number gets too big, we can ignore this button press and not continue (dead end)
		# Equaly, if we've already got this number before then no need to create another search branch
		if ($state.currentValue -gt 9999 -or $values.ContainsKey($state.currentValue)) { continue }

		$values[$state.currentValue]++
	
		foreach ($button in $buttons) {
			$searchSpace.Enqueue(
				[pscustomobject]@{
					currentValue = $state.currentValue
					nextButton   = $button
				}
			)
		}
	}
	$values.keys | Sum-Array

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 35332647
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
[System.GC]::Collect() # Cleanup all the objects we created, to avoid execution time increasing in subsequent runs
