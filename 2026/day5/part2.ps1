. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
	param ($Path)

	$buttons = (get-content $Path) -split " " | % {
		$_.TrimStart("[").TrimEnd("]")
	}


	$values = @{0=1}
	$searchSpace = [System.Collections.Queue]::new()

	foreach ($button in $buttons) {
		$searchSpace.Enqueue(
			[pscustomobject]@{
				currentValue   = 0
				nextButton     = $button
			}
		)	
	}

	while ($searchSpace.count) {

		$state = $searchSpace.Dequeue()
		switch ($state.nextButton) {
			"bksp" {
				[int]$state.currentValue = [math]::Truncate($state.currentValue / 10)
			}
			"oct" {
				[int]$state.currentValue = [int]([convert]::ToString($state.currentValue, 8))
			}
			{ $_.Length -eq 1 } {
				[int]$state.currentValue = $state.currentValue * 10 + [int]$_
			}
			{ $_ -match "\*" } {
				[int]$state.currentValue *= [int]$_.TrimStart("\*")
			}
			{ $_ -match "/" } {
				[int]$state.currentValue = [int][math]::Floor($state.currentValue / [int]$_.TrimStart("/"))
			}
			{ $_ -match "->" } {
				$a, $b = $_ -split "->"
				[int]$state.currentValue = [int]("$($state.currentValue)" -replace $a, $b)
			}
			Default {
				throw "Non-defined button type -> $_"
			}
		}

		# If the number gets too big, we can ignore this button press and not continue (dead end)
		# Equaly, if we've already got this number before then no need to create another search branch
		if($state.currentValue -gt 9999 -or $values.ContainsKey($state.currentValue)){continue}

		$values[$state.currentValue]++
	
		foreach ($button in $buttons) {
			$searchSpace.Enqueue(
				[pscustomobject]@{
					currentValue   = $state.currentValue
					nextButton     = $button
				}
			)
		}
	}
	$values.keys | Sum-Array

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 35332647
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

