. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
	param ($Path)

	$buttons = (get-content $Path) -split " " | % {
		$_.TrimStart("[").TrimEnd("]")
	}


	$values = @{}
	$searchSpace = [System.Collections.Queue]::new()

	foreach ($button in $buttons) {
		$searchSpace.Enqueue(
			[pscustomobject]@{
				currentValue   = 0
				nextButton     = $button
				buttonsPressed = 0
			}
		)	
	}

	while ($searchSpace.count) {

		$state = $searchSpace.Dequeue()
		$state.buttonsPressed++
		switch ($state.nextButton) {
			"bksp" {
				$state.currentValue = [math]::Truncate($state.currentValue / 10)
			}
			"oct" {
				$state.currentValue = [int]([convert]::ToString($state.currentValue, 8))
			}
			{ $_.Length -eq 1 } {
				$state.currentValue = $state.currentValue * 10 + [int]$_
			}
			{ $_ -match "\*" } {
				$state.currentValue *= [int]$_.TrimStart("\*")
			}
			{ $_ -match "/" } {
				$state.currentValue = [math]::Floor($state.currentValue / [int]$_.TrimStart("/"))
			}
			{ $_ -match "->" } {
				$a, $b = $_ -split "->"
				$state.currentValue = [int]("$($state.currentValue)" -replace $a, $b)
			}
			Default {
				throw "Non-defined button type -> $_"
			}
		}
		$values[[int]$state.currentValue]++
	
		if ($state.buttonsPressed -eq 3) { continue }
	
		foreach ($button in $buttons) {
			$searchSpace.Enqueue(
				[pscustomobject]@{
					currentValue   = $state.currentValue
					nextButton     = $button
					buttonsPressed = $state.buttonsPressed
				}
			)
		}
	}
	$values.keys | Sum-Array

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 4268
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

