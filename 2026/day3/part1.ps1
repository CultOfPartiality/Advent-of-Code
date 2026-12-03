. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
    param ($Path)

    $data = get-content $Path
    $width = $data[0].length
    $height = $data.count

    $trees = @{}
    for ($y = 0; $y -lt $height; $y++) {
        for ($x = 0; $x -lt $width; $x++) {
            if ($data[$y][$x] -eq "#") {
                $trees["$y,$x"] = 1
            }
        }
    }

    $squares = 0
    foreach ($treeKey in $trees.Keys) {
        $y, $x = [int[]]($treeKey -split ",")
    
        #We always assume we're the top left corner, so look for trees further along x 
        $hozTreeXs = ($x + 1)..($width - 1) | ? { $_ -ne $x } | ? { $trees.ContainsKey("$y,$_") }
        foreach ($hozX in $hozTreeXs) {
            #Need to find the two trees in the matching lower y layer
            $dist = $hozX - $x
            if ($y + $dist -ge $height) { continue }
            if ( $trees.ContainsKey("$($y+$dist),$($x)") -and $trees.ContainsKey("$($y+$dist),$($x+$dist)") ) {
                $squares++
            }
        }
    }
    $squares
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 1
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test2.txt" 1
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test3.txt" 2
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test4.txt" 5
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test5.txt" 30
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

