. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"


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

function Reaches-Location{
    param($region,$robot,[char[]]$path)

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
    return ($loc.x,$loc.y)
}
function Broadcast-Home {
    param($region)

    $state = @{
        botIndexes       = $region.robots | % { , @($_.x, $_.y) }
        instructionCount = 0
        botDistances = $region.robots | % { $_.distFromGoal }
        combinedDistance = $region.robots | % { $_.distFromGoal } | Sum-Array
        instructions     = ""
    }
    function Get-StateHash {
        param($state)
        
        #($state.botIndexes | % { $_ }) -join ","
        
        #Faster than above
        # $string = ""
        # for ($i = 0; $i -lt $state.botIndexes.count; $i++) {
        #     $string += "," + [string]$state.botIndexes[$i][0] + "," + [string]$state.botIndexes[$i][1]
        # }
        # $string

        #Even faster?
        $strings = foreach($index in $state.botIndexes){$index}
        $strings-join ","

    }
    function Get-StatePriority {
        param($state)
        #Care about instruction count the most, then by how close we actually are
        # ($state.instructionCount * 10000) + $state.combinedDistance

        #TODO vvvvvvvvvvvv
        #Initially we just care about getting as close as we can
        #Once we've got an upper bound, take the instruction count into consideration
        #FIXME Need to reprioritise all entries in the priority queue, else we'll end up having
        # to run all the old entries first before our better ones...
        # if($BestRoute -eq ""){
        #     $state.combinedDistance * 1000
        # }else{
        #   ($state.combinedDistance * 1000) + $state.instructionCount  
        # }

        # $state.combinedDistance
        $state.instructionCount + $state.combinedDistance
        # ($state.botDistances | sort)[-1]
        # $state.instructionCount
        # ($state.combinedDistance * 10000) + $state.instructionCount
    }
    $searchSpace = [System.Collections.Generic.PriorityQueue[psobject, int]]::New()
    $knownPositions = @{}
    $searchSpace.Enqueue($state, (Get-StatePriority $state))
    $knownPositions[(Get-StateHash $state)] = $state.combinedDistance

    #For the previous combined distance N, our action's resulting combined distance must be between n-3 and n+2 to be considered making progress
    #Using a priority queue, we'll always check the closest set first (for the smallest instruction count, that is)
    #Also keep track of positions we've hit before. If we see one again, we can bail
    $BestInstructionCount = [int]::MaxValue
    $BestRoute = ""
    while ($searchSpace.count) {
        $state = $searchSpace.Dequeue()
        if ($state.instructionCount -ge $BestInstructionCount) { continue }
        if ($state.botDistances -ge ($BestInstructionCount - $state.instructionCount)) { continue }
        foreach ($deltaWDir in (0, 1, "D"), (1, 0, "R"), (0, -1, "U"), (-1, 0, "L")) {
            $delta = $deltaWDir[0..1]
            # Generate the new state
            $newState = @{
                botIndexes       = [object[]]::new($state.botIndexes.count) #$state.botIndexes | % { , $_ }
                instructionCount = $state.instructionCount + 1
                combinedDistance = -1
                botDistances = @()
                instructions     = $state.instructions + $deltaWDir[2]
            }
            #Might be faster than just allocating above
            for ($i = 0; $i -lt $state.botIndexes.count; $i++) {
                $newState.botIndexes[$i] = $state.botIndexes[$i].clone()
            }

            for ($i = 0; $i -lt $state.botIndexes.count; $i++) {
                $newCoords = ($state.botIndexes[$i][0] + $delta[0]), ($state.botIndexes[$i][1] + $delta[1])
                if (!$region.cells[$newCoords].Wall) {
                    $newState.botIndexes[$i] = $newCoords
                }
            }
            # Check we haven't been here before
            $hash = Get-StateHash $newState
            if ($knownPositions.ContainsKey($hash)){
                if($knownPositions[$hash] -le $newState.instructionCount) { continue }
            }
            $knownPositions[$hash] = $newState.instructionCount
            $newState.botDistances = $newState.botIndexes | % { $region.cells[$_].distFromGoal }
            $newState.combinedDistance = $newState.botDistances | Sum-Array
            
            # Check we're actually making progress:
            #   Don't let all bots go backwards
            if (($newState.combinedDistance - ($newState.botIndexes.Count - 1)) -gt $state.combinedDistance) { continue }
            #   If we can't do better than than moving every bot directly to the goal in the instructions left
            if ($newState.botDistances -ge ($BestInstructionCount - $newState.instructionCount)) { continue }
            
            
            # Check if we're done, otherwise add the new state to the queue
            if ($newState.combinedDistance -eq 0) {
                if ($newState.instructionCount -ge $BestInstructionCount) { throw "shouldn't happen?" }
                $BestInstructionCount = $newState.instructionCount
                $BestRoute = $newState.instructions
                write-host "New best route: $BestRoute ($($BestRoute.length))"
                continue
            }
            $searchSpace.Enqueue($newState, (Get-StatePriority $newState))
        }
    }
    return $BestInstructionCount
}
    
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
    write-host "Finished parsing maps"
    #endregion

    # $regions | Foreach-Object -ThrottleLimit 5 -Parallel {
    $i = 0
    $regions | Foreach-Object {
        $i++
        $region = $PSItem
        
        #Work out the distance from the goal
        foreach ($goal in $region.goals) {
            a-star $region $goal
        }
        
        Broadcast-Home $region
        write-host "Finished $i/$($regions.count)"
    } | Multiply-Array
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" (21 * 16 * 34)
[GC]::Collect()
[GC]::WaitForPendingFinalizers()
[GC]::Collect()
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
[GC]::Collect()
[GC]::WaitForPendingFinalizers()
[GC]::Collect()