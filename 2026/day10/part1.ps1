. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
    param ($Path)

    #region Parse
    $regions = get-content $Path -Delimiter ([System.Environment]::NewLine * 2) | % {
        $lines = $_ -split [System.Environment]::NewLine
        $width, $height = $lines[0].Length, $lines.Count
        $region = @{
            cells  = [psobject[, ]]::new($width, $height)
            robots = @()
            goals  = @()
        }
        for ($y = 0; $y -lt $height; $y++) {
            for ($x = 0; $x -lt $width; $x++) {
                $region.cells[$x, $y] = [PSCustomObject]@{
                    x            = $x
                    y            = $y
                    wall         = $lines[$y][$x] -eq "#"
                    goal         = $lines[$y][$x] -eq "S"
                    distFromGoal = -1
                }
                if ($lines[$y][$x] -eq "@") {
                    $region.robots += $region.cells[$x, $y]
                }
                if ($lines[$y][$x] -eq "S") {
                    $region.goals += $region.cells[$x, $y]
                }
            }
        }
        $region
    }
    #endregion

    function a-star {
        param($region, $goal)

        $goal.distFromGoal = 0
        $searchSpace = [System.Collections.Queue]::new()
        $searchSpace.Enqueue($goal)

        while ($searchSpace.count) {
            $node = $searchSpace.Dequeue()
            (0, 1), (1, 0), (0, -1), (-1, 0) | % { $region.cells[($node.x + $_[0]), ($node.y + $_[1])] } | ? { !$_.wall -and $_.distFromGoal -eq -1 } | % {
                $_.distFromGoal = $node.distFromGoal + 1
                $searchSpace.Enqueue($_)
            }
        }
    }

    $total = 1
    foreach ($region in $regions) {
        foreach ($goal in $region.goals) {
            a-star $region $goal
        }
        $total *= $region.robots.distFromGoal | Sum-Array
    }

    $total


}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 48384
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
