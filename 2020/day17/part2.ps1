. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
	param ($Path)

	# Parse cells into hash; unlimited map area. Use 1 as alive; we can just sum the array 
	$data = get-content $Path
	$cells = @{}
	for ($y = 0; $y -lt $data.count; $y++) {
		for ($x = 0; $x -lt $data[0].length; $x++) {
			if ($data[$y][$x] -eq [char]"#") {
				$cells["$x,$y,0,0"] = 1
			}
		}
	}

	function Get-LiveNeighbourCount {
		param([int]$x, [int]$y, [int]$z, [int]$w)
		$total = 0
		$dead = @()
		for ($i = $x - 1; $i -le $x + 1; $i++) {
			for ($j = $y - 1; $j -le $y + 1; $j++) {
				for ($k = $z - 1; $k -le $z + 1; $k++) {
					for ($l = $w - 1; $l -le $w + 1; $l++) {
						if ($x -eq $i -and $y -eq $j -and $z -eq $k -and $w -eq $l) { continue } #Skip the calling cell
						if ($cells["$i,$j,$k,$l"]) {
							$total += 1
						}
						else {
							$dead += "$i,$j,$k,$l"
						}
					}
				}
			}
		}
		return $total, $dead
	}

	for ($cycle = 1; $cycle -le 6; $cycle++) {
		$newCells = @{}
		$deadList = [System.Collections.Generic.HashSet[string]]::new()

		#Check all living cells for staying living. While here, add all neighbouring dead cell indexes to a list to check for birth
		foreach ($coordString in $cells.keys) {
			$x, $y, $z, $w = [int[]]($coordString -split ",")
			$totalLive, $deadCellCoords = Get-LiveNeighbourCount $x $y $z $w
			$deadCellCoords | % { $null = $deadList.Add($_) }
			$newCells[$coordString] = $totalLive -in (2, 3) ? 1 : 0
		}

		#Check all dead cells in the list for birth
		foreach ($coordString in $deadList) {
			$x, $y, $z, $w = [int[]]($coordString -split ",")
			$totalLive, $null = Get-LiveNeighbourCount $x $y $z $w
			$newCells[$coordString] = $totalLive -eq 3 ? 1 : 0
		}

		#Copy NewCells to Cells
		$cells = $newCells.Clone()
	}

	$cells.Values | Sum-Array

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 848
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

