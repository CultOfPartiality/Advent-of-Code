. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"
# $Path = "$PSScriptRoot/input.txt"

function Solution {
	param ($Path)

	$roomsByName = [hashtable]::new() #Enforces that keys will be case sensitive; @{} isn't
	$rooms = get-content $Path -Delimiter ([System.Environment]::NewLine * 3) | % {
		$split = $_ -split ([System.Environment]::NewLine * 2)
		$room = [PSCustomObject]@{
			Name                      = ($split[0] -split "`"")[1]
			recurse                   = $split[1] -split [System.Environment]::NewLine
			mundane                   = $split[2] -split [System.Environment]::NewLine
			currentMap                = $null
			distancesBetweenEdges     = [PSCustomObject]@{
				UL = [ref][int64]-1
				UD = [ref][int64]-1
				UR = [ref][int64]-1
				LR = [ref][int64]-1
				LD = [ref][int64]-1
				RD = [ref][int64]-1
			}
			nextDistancesBetweenEdges = [PSCustomObject]@{
				UL = [int64]-1
				UD = [int64]-1
				UR = [int64]-1
				LR = [int64]-1
				LD = [int64]-1
				RD = [int64]-1
			}
		}
		$roomsByName[$room.name] = $room
		$room
	}


	# Ideation
	#
	# For mundane, we need to work out the optimal path length between any two sides
	# For 1 round of recursion, we can do the same, referencing the mundane results
	# For more rounds of recursion, we do the same referencing the previous results from the last round


	#Mundane first

	function Make-MundaneMap {
		param($mundane)

		$width = $mundane[0].length
		$height = $mundane.count
		$map = [psobject[, ]]::new($width, $height)
		for ($y = 0; $y -lt $height; $y++) {
			for ($x = 0; $x -lt $width; $x++) {
				$map[$x, $y] = [PSCustomObject]@{
					x         = $x
					y         = $y
					valid     = $mundane[$y][$x] -eq "."
					connected = @()
					dist      = -1
				}
			}
		}
		foreach ($cell in $map | ? { $_.valid }) {
			foreach ($delta in (0, 1), (0, -1), (1, 0), (-1, 0)) {
				$newX = $cell.x + $delta[0]
				$newY = $cell.y + $delta[1]
				if ($newX -lt 0 -or $newY -lt 0) { continue }
				if ($newX -ge $width -or $newY -ge $height) { continue }
				$newCell = $map[$newX, $newY]
				if ( $newCell.valid ) {
					$cell.connected += $newCell
				}
			}
		}
		$map
	}

	function dykstras {
		param($map, $start)

		#Reset
		# $map | ?{$_.valid} | %{$_.dist = -1}
		$map | % { $_.dist = -1 }

		$start.dist = 0
		$searchSpace = [System.Collections.Queue]::new()
		$searchSpace.Enqueue($start)

		while ($searchSpace.count) {
			$node = $searchSpace.Dequeue()
			$node.connected | ? { $_.dist -eq -1 } | % {
				$_.dist = $node.dist + 1
				$searchSpace.Enqueue($_)
			}
		}
	}

	function Calc-EdgeDistances {
		param ($room, $map)
		if (!$map) {
			$map = Make-MundaneMap $room.mundane
		}

		$maxX = [System.Linq.Enumerable]::Max([int[]]$map.x)
		$maxY = [System.Linq.Enumerable]::Max([int[]]$map.y)
		$entrances = @{
			top    = $map | ? { ($_.y -eq 0) -and $_.valid }
			bottom = $map | ? { ($_.y -eq $maxY) -and $_.valid }
			left   = $map | ? { ($_.x -eq 0) -and $_.valid }
			right  = $map | ? { ($_.x -eq $maxX) -and $_.valid }
		}

		#Work on the top first
		dykstras $map $entrances.top
		$room.distancesBetweenEdges.UL.value = $entrances.left.dist
		$room.distancesBetweenEdges.UR.value = $entrances.right.dist
		$room.distancesBetweenEdges.UD.value = $entrances.bottom.dist

		#Then the left
		dykstras $map $entrances.left
		$room.distancesBetweenEdges.LD.value = $entrances.bottom.dist
		$room.distancesBetweenEdges.LR.value = $entrances.right.dist

		#Then right
		dykstras $map $entrances.right
		$room.distancesBetweenEdges.RD.value = $entrances.bottom.dist
	}

	# Calc the distance between edges for the mundane case
	foreach ($room in $rooms) { Calc-EdgeDistances $room }


	###### At this point we don't care about the original mundane map


	# Also looking at the input, I suspect the valid entrances will only ever be in the centre edges (if not blocked)!
	# So we can safely reduce each level down to the same type; we don't have to worry about extra start/stops along the edge


	function Calc-RecurseEdgeDistances {
		param ($room, $map)

		$maxX = [System.Linq.Enumerable]::Max([int[]]$map.x)
		$maxY = [System.Linq.Enumerable]::Max([int[]]$map.y)
		$entrances = @{
			top    = $map | ? { ($_.y -eq 0) -and $_.x -eq $maxX / 2 }
			bottom = $map | ? { ($_.y -eq $maxY) -and $_.x -eq $maxX / 2 }
			left   = $map | ? { ($_.x -eq 0) -and $_.y -eq $maxY / 2 }
			right  = $map | ? { ($_.x -eq $maxX) -and $_.y -eq $maxY / 2 }
		}

		#Work on the top first
		dykstras-Recurse $map $entrances.top
		$room.nextDistancesBetweenEdges.UL = $entrances.left.dist
		$room.nextDistancesBetweenEdges.UR = $entrances.right.dist
		$room.nextDistancesBetweenEdges.UD = $entrances.bottom.dist

		#Then the left
		dykstras-Recurse $map $entrances.left
		$room.nextDistancesBetweenEdges.LD = $entrances.bottom.dist
		$room.nextDistancesBetweenEdges.LR = $entrances.right.dist

		#Then right
		dykstras-Recurse $map $entrances.right
		$room.nextDistancesBetweenEdges.RD = $entrances.bottom.dist
	}

	. "$PSScriptRoot/nodeNavigation.ps1"

	foreach ($room in $rooms) { Make-RecurseMap $rooms $room }

	1..9 | % {
		$recursion = $_
		foreach ($room in $rooms) {
			$map = $room.currentMap

			$maxX = [System.Linq.Enumerable]::Max([int[]]$map.x)
			$maxY = [System.Linq.Enumerable]::Max([int[]]$map.y)

			$entrances = @{
				top    = $map | ? { ($_.y -eq 0) -and $_.x -eq $maxX / 2 }
				bottom = $map | ? { ($_.y -eq $maxY) -and $_.x -eq $maxX / 2 }
				left   = $map | ? { ($_.x -eq 0) -and $_.y -eq $maxY / 2 }
				right  = $map | ? { ($_.x -eq $maxX) -and $_.y -eq $maxY / 2 }
			}

			dykstras-Recurse $map $entrances.top "U" #Start by coming down into the top centre
			$room.nextDistancesBetweenEdges.UL = $entrances.left.finalDist
			$room.nextDistancesBetweenEdges.UR = $entrances.right.finalDist
			$room.nextDistancesBetweenEdges.UD = $entrances.bottom.finalDist

			dykstras-Recurse $map $entrances.left "L"
			$room.nextDistancesBetweenEdges.LD = $entrances.bottom.finalDist
			$room.nextDistancesBetweenEdges.LR = $entrances.right.finalDist

			dykstras-Recurse $map $entrances.right "R"
			$room.nextDistancesBetweenEdges.RD = $entrances.bottom.finalDist
			write-host "At $recursion levels of recursion, the distance across $($room.name) is $($room.nextDistancesBetweenEdges.LR)"
		}
		foreach ($room in $rooms) {
			$room.distancesBetweenEdges.psobject.Properties | % {
				$room.distancesBetweenEdges.($_.name).Value = $room.nextDistancesBetweenEdges.($_.name)
			} #We're using references, so this should update everywhere?
		}
	}
	$roomsByName["T"].distancesBetweenEdges.LR.value
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 19472200
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

