. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
    param ($Path)

    #Build board, keeping all cells that are blank but connect to a wire in a hash
    $data = get-content $Path
    $width = $data[0].length
    $height = $data.count

    $ends = @()
    $groups = [System.Collections.ArrayList]::new()
    $board = [psobject[, ]]::new($width, $height)
    for ($x = 0; $x -lt $width; $x++) {
        for ($y = 0; $y -lt $height; $y++) {
            $board[$x, $y] = [pscustomobject]@{
                value      = $data[$y][$x]
                x          = $x
                y          = $y
                id         = $y * $width + $x
                groupIndex = $null
                options    = [char[]]("F", "L", "7", "J", "|", "-")
                neighbours = @()
                above      = $null
                below      = $null
                left       = $null
                right      = $null
            }
            if ($data[$y][$x] -in "F", "L", "7", "J", "|", "-") {
                $board[$x, $y].options = $board[$x, $y].value
                $board[$x, $y].groupIndex = $groups.add(@($board[$x, $y]))
            }
            if ($data[$y][$x] -eq ".") {
                $ends += $board[$x, $y]
            }
        }
    }
    foreach ($cell in $board) {
        if ($cell.y -ne 0) {
            $cell.neighbours += $board[$cell.x, ($cell.y - 1)]
            $cell.above = $board[$cell.x, ($cell.y - 1)]
        }
        if ($cell.y -ne ($height - 1)) {
            $cell.neighbours += $board[$cell.x, ($cell.y + 1)]
            $cell.below = $board[$cell.x, ($cell.y + 1)]
        }
        if ($cell.x -ne 0) {
            $cell.neighbours += $board[($cell.x - 1), $cell.y]
            $cell.left = $board[($cell.x - 1), $cell.y]
        }
        if ($cell.x -ne ($width - 1)) {
            $cell.neighbours += $board[($cell.x + 1), $cell.y]
            $cell.right = $board[($cell.x + 1), $cell.y]
        }
    }

    function Get-WiresConnectedCells {
        param($cell, $possibleWire)
        $connected = switch ( $possibleWire ? $possibleWire : $cell.value) {
            "7" { $cell.left, $cell.below }
            "L" { $cell.above, $cell.right }
            "F" { $cell.below, $cell.right }
            "J" { $cell.above, $cell.left }
            "|" { $cell.above, $cell.below }
            "-" { $cell.left, $cell.right }
        }
        return $connected
    }

    function merge-groups {
        param($keptIndex, $absorbedIndex)
    
        $absorbedGroup = $groups[$absorbedIndex]
        foreach ($absorbedCell in $absorbedGroup) {
            $absorbedCell.groupIndex = $keptIndex
            $groups[$keptIndex] += $absorbedCell
        }
        $groups[$absorbedIndex] = @()
    }

    #Loop over all current wires, checking for groups we can join, and adding the group index to the ends that they lead to
    foreach ($cell in $board) {
        Get-WiresConnectedCells $cell | ? { $_.value -notin $null, "#" } | % {
            #Fill in empty cells that are at the end of a wire in with the valid group
            if ($null -eq $_.groupIndex) {
                $_.groupIndex = $cell.groupIndex
                $groups[$cell.groupIndex] += $_
            }
            elseif ($_.groupIndex -ne $cell.groupIndex) {
                merge-groups $cell.groupIndex $_.groupIndex
            }
        }
    }

    function print-board {
        for ($y = 0; $y -lt $height; $y++) {
            $row = ""
            for ($x = 0; $x -lt $width; $x++) { $row += $board[$x, $y].value }
            write-host $row
        }
    }

    function print-boardGroups {
        for ($y = 0; $y -lt $height; $y++) {
            $rowNormal = ""
            $rowGroups = ""
            for ($x = 0; $x -lt $width; $x++) {
                $rowNormal += $board[$x, $y].value
                if ($board[$x, $y].value -eq "#") { $rowGroups += " " }
                else {
                    $rowGroups += $board[$x, $y].groupIndex -ge 0 ?
                    [char]([int][char]'A' + $board[$x, $y].groupIndex) :
                    'z'
                }
            }
            write-host "$rowNormal    $rowGroups"
        }
    }

    function Assess-Options {
        param($end)

        #Remove those we know are blocked by the surrounding values
        if ($end.above.value -in "-", "L", "J", "#", $null) { $end.options = $end.options | ? { $_ -notin "L", "J", "|" } }
        if ($end.below.value -in "-", "7", "F", "#", $null) { $end.options = $end.options | ? { $_ -notin "7", "F", "|" } }
        if ($end.left.value -in "|", "7", "J", "#", $null) { $end.options = $end.options | ? { $_ -notin "7", "J", "-" } }
        if ($end.right.value -in "|", "L", "F", "#", $null) { $end.options = $end.options | ? { $_ -notin "L", "F", "-" } }

        #Ensure we have only values that can join these
        if ($end.above.value -in "|", "7", "F") { $end.options = $end.options | ? { $_ -in "L", "J", "|" } }
        if ($end.below.value -in "|", "J", "L") { $end.options = $end.options | ? { $_ -in "7", "F", "|" } }
        if ($end.left.value -in "-", "F", "L") { $end.options = $end.options | ? { $_ -in "7", "J", "-" } }
        if ($end.right.value -in "-", "J", "7") { $end.options = $end.options | ? { $_ -in "L", "F", "-" } }

        #If we already know which group we need to join to, don't let us point to "." that's in the same group
        if ($end.options.count -gt 1 -and $null -ne $end.groupIndex) {
            if ($end.above.value -eq "." -and $end.above.groupIndex -eq $end.groupIndex) { $end.options = $end.options | ? { $_ -notin "J", "L", "|" } }
            if ($end.below.value -eq "." -and $end.below.groupIndex -eq $end.groupIndex) { $end.options = $end.options | ? { $_ -notin "F", "7", "|" } }
            if ($end.left.value -eq "." -and $end.left.groupIndex -eq $end.groupIndex) { $end.options = $end.options | ? { $_ -notin "J", "7", "-" } }
            if ($end.right.value -eq "." -and $end.right.groupIndex -eq $end.groupIndex) { $end.options = $end.options | ? { $_ -notin "L", "F", "-" } }
        }
        
        if($end.options.count -lt 1){
            throw "Blank cell has no valid options"
        }

        if ($end.options.count -eq 1) {
            $end.value = [char]$end.options

            $connected = Get-WiresConnectedCells $end

            if ($null -eq $end.groupIndex) {
                # Check each end that we point at.
                #   If no groups, create a new one
                #   If only one group index, join that group
                #   If two, merge groups
                $ConnectedGroupIndexes = $connected | % { $_.groupIndex }
                $ConnectedGroupIndexes = $ConnectedGroupIndexes.where({ $_ -ne $null })

                # No connected cells have a group, so add this to a new group
                if ($ConnectedGroupIndexes.count -eq 0) {
                    $unusedGroups = 0..($groups.Count - 1) | ? { $groups[$_].count -eq 0 }
                    if ($unusedGroups) {
                        $groups[$unusedGroups[0]] += $end 
                        $end.groupIndex = $unusedGroups[0]
                    }
                    else {
                        $end.groupIndex = $groups.add(@($end))
                    }
                }
                # Only one end has a group, so add to that existing group
                elseif($ConnectedGroupIndexes.count -eq 1){
                    $end.groupIndex = $ConnectedGroupIndexes[0]
                    $groups[$end.groupIndex] += $end
                }
                # Both ends have groups. Given how we're filtering this must be the only wire that fits here
                # so if the groups don't match, merge them
                elseif($ConnectedGroupIndexes.count -eq 2){
                    $end.groupIndex = $ConnectedGroupIndexes[0]
                    $groups[$ConnectedGroupIndexes[0]] += $end
                    if($ConnectedGroupIndexes[0] -ne $ConnectedGroupIndexes[1]){
                        merge-groups $ConnectedGroupIndexes[0] $ConnectedGroupIndexes[1]
                    }
                }
            }

            #Once we know this cell has a group, set the group indexes for any blanks we point at
            $connected | ? { $null -eq $_.groupIndex } | % {
                $_.groupIndex = $end.groupIndex
                $groups[$end.groupIndex] += $_
            }

            #Trigger a group merge if possible
            if($connected[0].groupIndex -ne $connected[1].groupIndex){
                merge-groups $connected[0].groupIndex $connected[1].groupIndex
            }

            return $true
        }
        return $false
    }

    function Logical-Fill {
        # Reduce options down for every cell, until no more can be worked out
        $wires = 0
        do {
            $wiresPrev = $wires
            $newEnds = @()
            foreach ($end in $ends) {
                if (Assess-Options $end $groups) {
                    $wires++
                    # write-host
                    # print-boardGroups
                    continue
                }
                # No good yet, keep looking
                $newEnds += $end
            }
            $ends = $newEnds
            write-host "$($ends.count) blanks still to locate"
        }while ($wires -ne $wiresPrev)
        $ends
    }

    # print-boardGroups
    $ends = Logical-Fill
    
    if($ends.count -gt 0){
        throw "Error - A blank cell couldn't be located"
    }

    #Once the board is complete, check the cost
    $wireCosts = @{
        [char]"|" = 2
        [char]"-" = 3
        [char]"F" = 5
        [char]"7" = 7
        [char]"L" = 11
        [char]"J" = 13
    }
    $TotalCost = 0
    foreach ($cell in $board) {
        $TotalCost += $wireCosts[$cell.value] * (1 + $cell.y + 1000 * $cell.x)
    }
    $TotalCost

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 662985
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test3.txt" 2663193
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
