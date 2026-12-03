. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test2_2.txt"

function Solution {
    param ($Path)

    $data = get-content $Path
    $width = $data[0].length
    $height = $data.count

    $trees = @{}
    for ($y = 0; $y -lt $height; $y++) {
        for ($x = 0; $x -lt $width; $x++) {
            if ($data[$y][$x] -eq "#") {
                $trees[$y * $width + $x] = [PSCustomObject]@{
                    x = $x
                    y = $y
                }
            }
        }
    }

    #Neat idea, but the function call makes this ~5x slower :(
    function Invalid-Tree{
        param($x,$y)
        if($X -lt 0 -or $X -ge $width -or $y -lt 0 -or $y -ge $height){return $true}
        return !$trees.ContainsKey($y * $width + $x)
    }

    $squares = 0
    $keys = [array]$trees.Keys
    for ($i = 0; $i -lt $keys.Count; $i++) {
        for ($j = $i + 1; $j -lt $keys.Count; $j++) {
            $tree1 = $trees[$keys[$i]]
            $tree2 = $trees[$keys[$j]]

            #To avoid picking up vertical lines; those squares are caught by the horizontal top line
            if($tree1.x -eq $tree2.x){continue}

            #Since we're only considering each pair once, reorder the points to be left-to-right, top-to-bottom
            if ($tree2.x -lt $tree1.x) {$tree1, $tree2 = $tree2, $tree1}
            #If we have to flip twice to fix x and y, then they're not a valid edge so bail
            if ($tree2.y -lt $tree1.y) { continue }
        
            #First edge defines our distances
            $dX = $tree2.x - $tree1.x
            $dY = $tree2.y - $tree1.y

            #Second edge - Rotate around tree 2 anti-clockwise
            # if(Invalid-Tree -x ($tree2.x - $dY) -y ($tree2.y + $dx)){continue}
            $tree3X = $tree2.x - $dY
            $tree3Y = $tree2.y + $dx
            if($tree3Y -lt 0 -or $tree3Y -ge $height){continue}
            if($tree3X -lt 0 -or $tree3X -ge $width){continue}
            $tree3Index = $tree3Y * $width + $tree3X
            if (!$trees.ContainsKey($tree3Index)) { continue }
            
            #Third edge - Rotate around tree 1 clockwise
            # if(Invalid-Tree -x ($tree1.x - $dY) -y ($tree1.y + $dx)){continue}
            $tree4X = $tree1.x - $dY
            $tree4Y = $tree1.y + $dx
            if($tree4X -lt 0 -or $tree4X -ge $width){continue}
            if($tree4Y -lt 0 -or $tree4Y -ge $height){continue}
            $tree4Index = $tree4Y * $width + $tree4X
            if (!$trees.ContainsKey($tree4Index)) { continue }
    
            #Since only consider the top tree to right tree, and exclude vertical lines, if we get here then these
            #the edge between tree 1 and 2 defines a unique square
            $squares++
        }
    }

    $squares
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2_1.txt" 1
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2_2.txt" 1
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2_3.txt" 6
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2_5.txt" 196
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
[System.GC]::Collect()
