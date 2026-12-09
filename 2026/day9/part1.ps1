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
    $wires = 0
    $board = [psobject[, ]]::new($width, $height)
    for ($x = 0; $x -lt $width; $x++) {
        for ($y = 0; $y -lt $height; $y++) {
            $board[$x, $y] = [pscustomobject]@{
                value      = $data[$y][$x]
                x          = $x
                y          = $y
                options    = [char[]]("F", "L", "7", "J", "|", "-")
                neighbours = @()
                above      = $null
                below      = $null
                left       = $null
                right      = $null
            }
            if ($data[$y][$x] -in "F", "L", "7", "J") { $wires++ }
            if ($data[$y][$x] -eq ".") {
                $ends += $board[$x, $y]
            }
        }
    }
    foreach ($end in $ends) {
        if ($end.y -ne 0) {
            $end.neighbours += $board[$end.x, ($end.y - 1)]
            $end.above = $board[$end.x, ($end.y - 1)]
        }
        if ($end.y -ne ($height - 1)) {
            $end.neighbours += $board[$end.x, ($end.y + 1)]
            $end.below = $board[$end.x, ($end.y + 1)]
        }
        if ($end.x -ne 0) {
            $end.neighbours += $board[($end.x - 1), $end.y]
            $end.left = $board[($end.x - 1), $end.y]
        }
        if ($end.x -ne ($width - 1)) {
            $end.neighbours += $board[($end.x + 1), $end.y]
            $end.right = $board[($end.x + 1), $end.y]
        }
    }

    function print-board {
        for ($y = 0; $y -lt $height; $y++) {
            $row = ""
            for ($x = 0; $x -lt $width; $x++) { $row += $board[$x, $y].value }
            write-host $row
        }
    }

    do {
        $wiresPrev = $wires
        $newEnds = @()
        foreach ($end in $ends) {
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
            
            if ($end.options.count -eq 1) {
                $end.value = [char]$end.options
                $wires++
                continue
            }

            # No good yet, keep looking
            $newEnds += $end
        }
        $ends = $newEnds
    }while ($wires -ne $wiresPrev)

    write-host ""
    print-board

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
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 290521
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2.txt" 50104
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test3.txt" 1853455
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
write-host "Not 3223339266"

