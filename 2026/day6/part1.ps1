. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
	param ($Path)

	#Build the grid
	$grid = @{}
	get-content $Path | % {
		[int]$light, $rawConns = $_ -split "-"
		[int[]]$conns = $rawConns -split ","
		$grid[$light] = [PSCustomObject]@{
			Light          = $light
			Connections    = [System.Collections.Generic.HashSet[int]]$conns
			DistFromCorner = -1
		}
	}

	#Build the connections list
	$initialKeys = $grid.Keys | % { $_ }
	foreach ($gridKey in $initialKeys) {
		foreach ($con in $grid[$gridKey].Connections) {
			if (!$grid.ContainsKey($con)) {
				$grid[$con] = [PSCustomObject]@{
					Light          = $con
					Connections    = [System.Collections.Generic.HashSet[int]]@()
					DistFromCorner = -1
				}
			}
			$null = $grid[[int]$con].Connections.add($gridKey)
		}
	}

	#Find the corners, we'll do A* or something to walk from the corners to fine the furthest away point
	$corners = $grid.Values | ? { $_.Connections.count -eq 2 } | % { $_.DistFromCorner = 0; $_ }
	$searchSpace = [System.Collections.Generic.PriorityQueue[psobject, int]]::new()
	$corners | % { $searchSpace.Enqueue($_, $_.DistFromCorner) }

	while ($searchSpace.count) {
		$node = $searchSpace.Dequeue()
		$options = $node.connections | ? { $grid[$_].DistFromCorner -eq -1 } | % { $grid[$_] }
		$options | % {
			$_.DistFromCorner = $node.DistFromCorner + 1
			$searchSpace.Enqueue($_, $_.DistFromCorner)
		}
	}

	($grid.values | sort DistFromCorner -Descending -Top 1).Light

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 6
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

