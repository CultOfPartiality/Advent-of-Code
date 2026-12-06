. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$params = @{Path = "$PSScriptRoot/testcases/test1.txt"; knownCoords = @((11, 20), (10, 22), (12, 20)); resultNode = 7 }


function ArePoints-Clockwise {
	param($points)

	$cx = ($points | % { $_[0] } | Sum-Array) / 3
	$cy = ($points | % { $_[1] } | Sum-Array) / 3

	$shiftedPoints = $points | % { , (($_[0] - $cx), ($_[1] - $cy)) }
	$angles = $shiftedPoints | % { [math]::Atan2($_[1], $_[0]) } | % { $_ -ge 0 ? $_ : $_ + 2 * [math]::PI }
	
	return $angles[0] -lt $angles[1] -and $angles[1] -lt $angles[2]
}


function Solution {
	param ($params)


	#Build the grid
	$grid = @{}
	get-content $params.Path | % {
		[int]$light, $rawConns = $_ -split "-"
		[int[]]$conns = $rawConns -split ","
		$grid[$light] = [PSCustomObject]@{
			Light                 = $light
			ConnectedLightNumbers = [System.Collections.Generic.HashSet[int]]$conns
			Connected             = @()
			x                     = -1
			y                     = -1
		}
	}

	#Build the ConnectedLightNumbers list
	$initialKeys = $grid.Keys | % { $_ }
	foreach ($light in $initialKeys) {
		foreach ($con in $grid[$light].ConnectedLightNumbers) {
			if (!$grid.ContainsKey($con)) {
				$grid[$con] = [PSCustomObject]@{
					Light                 = $con
					ConnectedLightNumbers = [System.Collections.Generic.HashSet[int]]@()
					Connected             = @()
					x                     = -1
					y                     = -1
				}
			}
			$null = $grid[[int]$con].ConnectedLightNumbers.add($light)
		}
	}
	foreach ($obj in $grid.Values) {
		$obj.Connected = $obj.ConnectedLightNumbers | % { $grid[$_] }
	}

	#From a corner light, start at (0,0)
	$corners = $grid.Values | ? { $_.Connected.count -eq 2 }
	$corners[0].x = 0
	$corners[0].y = 0

	#Walk up one side, each connection that has three ConnectedLightNumbers itself is on the edge. Do this until we hit on with 2 (the next corner)
	#Starting with cons 0, this will be walking up in y
	$nextInY = $corners[0].Connected[0]
	$lastY = 0
	do {
		$nextInY.x = 0
		$nextInY.y = $lastY + 1
		$lastY++
		$nextInY = $nextInY.Connected | ? { $_.Connected.count -le 3 -and $_.y -eq -1 }
	}while ($nextInY.Connected.count -eq 3)
	$nextInY.x = 0
	$nextInY.y = $lastY + 1

	#Then, walk up each column, always going to the node still at (-1,-1) but has 2 connections fully located
	$baseNext = $corners[0].Connected[1]
	$lastX = 1
	do {
		$nextInY = $baseNext
		$lastY = 0
		do {
			$nextInY.x = $lastX
			$nextInY.y = $lastY
			$lastY++
			$nextInY = $nextInY.Connected | ? {
				$_.y -eq -1 -and
				($_.Connected.y -ne -1).count -eq 2
			}
		}while ($nextInY)
		$lastX++

		$baseNext = $baseNext.Connected | ? { $_.x -eq -1 -and $_.y -eq -1 }
	}while ($baseNext)


	#Each node is now fully located, so check what operations we need to do to light 1, 2, and 3 to get them into the right location
	$currentPoints = 1..3 | % { , ($grid[$_].x, $grid[$_].y) }

	# Check if a flip is required - Is A->B->C->A clockwise/anticlockwise for both the current points, and the intended points?
	# If not, exchange x and y to do a flip.
	if ( (ArePoints-Clockwise $params.knownCoords) -ne (ArePoints-Clockwise $currentPoints) ) {
		write-host "Flip required"
		foreach ($obj in $grid.Values) {
			$obj.x, $obj.y = $obj.y, $obj.x
		}
		$currentPoints = 1..3 | % { , ($grid[$_].x, $grid[$_].y) }
	}

	# Check if a rotation is required;
	$rotations = 0
	while ($true) {
	
		#Translate based on position of light 1
		$dx, $dy = ($params.knownCoords[0][0] - $grid[1].x), ($params.knownCoords[0][1] - $grid[1].y)
		foreach ($obj in $grid.Values) {
			$obj.x += $dx
			$obj.y += $dy
		}

		#Check light 2 and 3. If they're on we can bail
		if (
			$grid[2].x -eq $params.knownCoords[1][0] -and
			$grid[2].y -eq $params.knownCoords[1][1] -and
			$grid[3].x -eq $params.knownCoords[2][0] -and
			$grid[3].y -eq $params.knownCoords[2][1]
		) { break }

		#Else, we're going to have to do a rotation and try again. We're just going to always rotate clockwise
		write-host "Translation no good, rotating clockwise"
		$rotations++
		if($rotations -eq 4){
			write-host "Flip required (again)???"
			foreach ($obj in $grid.Values) {
				$obj.x, $obj.y = $obj.y, $obj.x
			}
			$currentPoints = 1..3 | % { , ($grid[$_].x, $grid[$_].y) }
		}
		if($rotations -eq 8){throw "Error, we've already tried every rotation with every flip..."}
		foreach ($obj in $grid.Values) {
			$obj.x, $obj.y = $obj.y, - $obj.x
		}
	}
	"{0},{1}" -f $grid[$params.resultNode].x, $grid[$params.resultNode].y

}
Unit-Test  ${function:Solution} @{path = "$PSScriptRoot/testcases/test1.txt"; knownCoords = @((11, 20), (10, 22), (12, 20)); resultNode = 7 } "12,22"
$measuredTime = measure-command { $result = Solution @{path = "$PSScriptRoot\input.txt"; knownCoords = @((47, 30), (29, 59), (56, 35)); resultNode = 2026 } }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
write-host "Not 38,49" -ForegroundColor Red

