. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

# function Solution {
#     param ($Path)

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

function merge-groups {
    param($keptIndex, $absorbedIndex)
    
    $absorbedGroup = $groups[$absorbedIndex]
    foreach ($absorbedCell in $absorbedGroup) {
        $absorbedCell.groupIndex = $keptIndex
        $groups[$keptIndex] += $absorbedCell
    }
    $groups[$absorbedIndex] = @()
}

#Loop over all current wires, checking for groups we can join
foreach ($cell in $board) {
    $compareCells = switch ($cell.value) {
        "7" { $cell.left, $cell.below }
        "L" { $cell.above, $cell.right }
        "F" { $cell.below, $cell.right }
        "J" { $cell.above, $cell.left }
        "|" { $cell.above, $cell.below }
        "-" { $cell.left, $cell.right }
    }
    $compareCells | ? { $_.value -notin $null, ".", "#" } | % {
        if ($_.groupIndex -ne $cell.groupIndex) { merge-groups $cell.groupIndex $_.groupIndex }
    }
}

function print-board {
    for ($y = 0; $y -lt $height; $y++) {
        $row = ""
        for ($x = 0; $x -lt $width; $x++) { $row += $board[$x, $y].value }
        write-host $row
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
    if ($end.above.value -in "|", "7", "F") {$end.options = $end.options | ? { $_ -in "L", "J", "|" } }
    if ($end.below.value -in "|", "J", "L") { $end.options = $end.options | ? { $_ -in "7", "F", "|" } }
    if ($end.left.value -in "-", "F", "L") { $end.options = $end.options | ? { $_ -in "7", "J", "-" } }
    if ($end.right.value -in "-", "J", "7") { $end.options = $end.options | ? { $_ -in "L", "F", "-" } }

    
        
    if ($end.options.count -eq 1) {
        $end.value = [char]$end.options

        # Check each end. If only one group index, join that group
        # If 2, then merge groups
        $ConnectedGroupIndexes = switch ($end.value) {
            "7" { $end.left.groupIndex , $end.below.groupIndex }
            "L" { $end.above.groupIndex, $end.right.groupIndex }
            "F" { $end.below.groupIndex, $end.right.groupIndex }
            "J" { $end.above.groupIndex, $end.left.groupIndex }
            "|" { $end.above.groupIndex, $end.below.groupIndex }
            "-" { $end.left.groupIndex , $end.right.groupIndex }
        }
        $ConnectedGroupIndexes = $ConnectedGroupIndexes.where({$_ -ne $null})
        switch($ConnectedGroupIndexes.count){
            0 { # Add a new group
                $unusedGroups = 0..($groups.Count-1) | ?{$groups[$_].count -eq 0}
                if($unusedGroups){
                    $groups[$unusedGroups[0]] += $end 
                    $end.groupIndex = $unusedGroups[0]
                }
                else{
                    $end.groupIndex = $groups.add(@($end))
                }
            } 
            1 { # Add to existing group
                $end.groupIndex = $ConnectedGroupIndexes[0]
                $groups[$end.groupIndex] += $end
            }
            2 { # If the groups are the same, we're either done or cooked. If different, merge groups
                if($ConnectedGroupIndexes[0] -eq $ConnectedGroupIndexes[1]){
                    throw "This should only happen on the last piece"
                }
                else{
                    $end.groupIndex = $ConnectedGroupIndexes[0]
                    $groups[$ConnectedGroupIndexes[0]] += $end
                    merge-groups $ConnectedGroupIndexes[0] $ConnectedGroupIndexes[1]
                }    
            }       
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
                continue
            }
            # No good yet, keep looking
            $newEnds += $end
        }
        $ends = $newEnds
    }while ($wires -ne $wiresPrev)
}


Logical-Fill
write-host "`nInitial Fill:"
print-board




# For each cell with options
#   1. keep track of which group the cell is in




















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

# }
# Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 662985
# Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test3.txt" 2663193
# $measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
# Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
