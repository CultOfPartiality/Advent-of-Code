. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"


function dykstras {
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

function min-path {
    param($region, $robot)

    $location = $robot
    $minPath = @()
    while (!$location.goal) {
        $right = $region.cells[($location.x + 1), ($location.y)]
        if (!$right.wall -and $right.distFromGoal -lt $location.distFromGoal) {
            $minPath += "R"
            $location = $right
            continue
        }
        $left = $region.cells[($location.x - 1), ($location.y)]
        if (!$left.wall -and $left.distFromGoal -lt $location.distFromGoal) {
            $minPath += "L"
            $location = $left
            continue
        }
        $up = $region.cells[($location.x), ($location.y - 1)]
        if (!$up.wall -and $up.distFromGoal -lt $location.distFromGoal) {
            $minPath += "U"
            $location = $up
            continue
        }
        $down = $region.cells[($location.x), ($location.y + 1)]
        if (!$down.wall -and $down.distFromGoal -lt $location.distFromGoal) {
            $minPath += "D"
            $location = $down
            continue
        }
    }
    return $minPath
}

function Reaches-Shelter{
    param($region,$robot,$path)

    $loc = $robot
    foreach($op in $path){
        $next = switch ($op) {
            "U" { $region.cells[($loc.x),($loc.y-1)] }
            "D" { $region.cells[($loc.x),($loc.y+1)] }
            "L" { $region.cells[($loc.x-1),($loc.y)] }
            "R" { $region.cells[($loc.x+1),($loc.y)] }
        }
        if(!$next.wall){
            $loc = $next
        }
    }
    return $loc.goal
}

function Broadcast-Home {
    param($region)

    $state = $region.robots |%{,(min-path $region $_)}
    
    #Unsure at this state what a good priority metric is.
    #Perhaps (after trying below), the number of differences between the strings? Wagner-Fischer?
    function Get-StatePriority{
        param($state)
        $measured = $state | %{$_.count} | measure -Maximum -Minimum
        $measured.Maximum - $measured.Minimum
    }
    
    $searchSpace = [System.Collections.Generic.PriorityQueue[psobject,int]]::New()
    $searchSpace.Enqueue($state,(Get-StatePriority $state))

    while($searchSpace.count){
        $state = $searchSpace.Dequeue()
        if()
    }
}
    
# function Solution {
#     param ($Path)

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
write-host "Finished parsing maps"
#endregion

# $regions | Foreach-Object -ThrottleLimit 5 -Parallel {
$i = 0
$regions | Foreach-Object {
    $i++
    $region = $PSItem

    #Work out the distance from the goal
    foreach ($goal in $region.goals) {
        dykstras $region $goal
    }

    Broadcast-Home $region
    write-host "Finished $i/$($regions.count)"
} | Multiply-Array
# }
# Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" (21 * 16 * 34)
# $measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
# Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
[GC]::Collect()
[GC]::WaitForPendingFinalizers()
[GC]::Collect()