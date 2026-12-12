function Make-RecurseMap {
	param($rooms, $room)

	$width = $room.recurse[0].length
	$height = $room.recurse.count
	$map = [psobject[, ]]::new($width, $height)
	for ($y = 0; $y -lt $height; $y++) {
		for ($x = 0; $x -lt $width; $x++) {
			$map[$x, $y] = [PSCustomObject]@{
				x           = $x
				y           = $y
				cellType    = $room.recurse[$y][$x]
				connections = @{}
				dist        = -1
				finalDist   = -1
			}
		}
	}
	foreach ($cell in $map) {
		$cell.connections["D"] = @()
		$cell.connections["U"] = @()
		$cell.connections["L"] = @()
		$cell.connections["R"] = @()

		$distancesRoom = $rooms | ? { $_.name -ceq $cell.cellType }
		$distances = ($rooms | ? { $_.name -ceq $cell.cellType }).distancesBetweenEdges

		foreach ($x in $distances.PSObject.Properties ) {
			if ($x.value -eq -1) { continue }
			switch ($x.name) {
				"UL" {
					$node = $cell.x -eq 0 ? $null : $map[($cell.x - 1), $cell.y]
					# Came in via the up side, and we moved through this node to the left. In the connected node (the next one), we moved in via the right
					$cell.connections["U"] += @{
						node  = $node
						dir   = "R"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
					$node = ($cell.y -eq 0 ) ? $null : $map[($cell.x), ($cell.y - 1)]
					# Came in via left, and we moved through this node upwards. In the next node, we'll have come in via the bottom
					$cell.connections["L"] += @{
						node  = $node
						dir   = "D"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
					
				}
				"UR" {
					$node = $map[($cell.x + 1), $cell.y]
					#Always let us go right
					$cell.connections["U"] += @{
						node  = $node
						dir   = "L"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
					$node = $cell.y -eq 0 ? $null : $map[($cell.x), ($cell.y - 1)]
					$cell.connections["R"] += @{
						node  = $node
						dir   = "D"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
				}
				"UD" {
					$node = $map[$cell.x, ($cell.y + 1)]
					$cell.connections["U"] += @{
						node  = $node
						dir   = "U"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
					$node = $cell.y -eq 0 ? $null : $map[$cell.x, ($cell.y - 1)]
					$cell.connections["D"] += @{
						node  = $node
						dir   = "D"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
				}
				"LD" {
					$node = $cell.x -eq 0 ? $null : $map[($cell.x - 1), $cell.y]
					# Came in via the down side, and we moved through this node to the left
					$cell.connections["D"] += @{
						node  = $node
						dir   = "R"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
					$node = $map[($cell.x), ($cell.y + 1)]
					# Came in via the left side, and we moved through this node downwards
					$cell.connections["L"] += @{
						node  = $node
						dir   = "U"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
				}
				"LR" {
					$node = $cell.x -eq 0 ? $null : $map[($cell.x - 1), $cell.y]
					# Came in via right, and we moved through this node to the left
					$cell.connections["R"] += @{
						node  = $node
						dir   = "R"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
					$node = $map[($cell.x + 1), ($cell.y)]
					# Came in via left, and we moved through this node to the right
					$cell.connections["L"] += @{
						node  = $node
						dir   = "L"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
					
				}
				"RD" {
					$node = $map[($cell.x + 1), $cell.y]
					# Came in via down, and we moved through this node to the right
					$cell.connections["D"] += @{
						node  = $node
						dir   = "L"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
					$node = $map[($cell.x), ($cell.y + 1)]
					# Came via moving right, and we moved through this node downwards
					$cell.connections["R"] += @{
						node  = $node
						dir   = "U"
						steps = $distancesRoom.distancesBetweenEdges.$_
					}
				}
			}
		}
	}

	$room.currentMap = $map
}

function dykstras-Recurse {
	param($map, $start, $dir)

	#Reset
	$map | % {
		$_.dist = -1
		$_.finalDist = -1
	}
	$start.dist = 0

	$state = [PSCustomObject]@{
		node        = $start
		cameFromDir = $dir
	}

	$searchSpace = [System.Collections.Generic.PriorityQueue[psobject, int64]]::new()
	$searchSpace.Enqueue($state, 0)

	while ($searchSpace.count) {
		$state = $searchSpace.Dequeue()
		
		$connections = $state.node.connections[$state.cameFromDir]
		#$connections -> each holds the node, direction in, and steps between the previous direction and here

		foreach ($connection in $connections) {
			if($connection.steps.value -eq -1){continue}
			$steps = $state.node.dist + $connection.steps.value + 1
			if (!$connection.node) {
				#This is an exit out, store our resulting exit steps
				# $state.node.finalDist = $state.node.finalDist -eq -1 ? $steps-1 : [math]::min($state.node.finalDist,($steps -1))
				$state.node.finalDist = $steps - 1
				continue
			}
			if ($connection.node.dist -ne -1 -and $connection.node.dist -lt $steps) { continue }
			$newState = [pscustomobject]@{
				node        = $connection.node
				cameFromDir = $connection.dir
			}
			$connection.node.dist = $steps

			$searchSpace.Enqueue($newState, $steps)
		} 
	}
}

