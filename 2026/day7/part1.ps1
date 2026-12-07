
. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
    param ($Path)

    $nodes = @{}
    $instructions = @{}
    get-content $Path | % {
        [string]$nodeName, $instruction = $_ -split " is "
        $nodes[$nodeName] = [PSCustomObject]@{
            NodeName = $nodeName
            x        = $null
            y        = $null
        }
    
        if ($_ -match " is at ") {
            $null, $stringCoords = $_ -split " is at "
            $nodes[$nodeName].x, $nodes[$nodeName].y = [int[]]($stringCoords -split ",")
        }
        else {
            $instructions[$nodeName] = [PSCustomObject]@{
                NodeName    = $nodeName
                Instruction = $instruction
            }
        }
    }

    function locate-node {
        param($direction)
        $node = $nodes[$direction.NodeName]

        switch ($direction.Instruction) {
            { $_ -match "between" } {
                $a, $b = ($_ -split " ")[1, 3] | % { $nodes[$_] }
                if ($null -eq $a.x) { locate-node $instructions[$a.NodeName] }
                if ($null -eq $b.x) { locate-node $instructions[$b.NodeName] }
            
                $node.x = [math]::min($a.x, $b.x) + [math]::abs($b.x - $a.x) / 2
                $node.y = [math]::min($a.y, $b.y) + [math]::abs($b.y - $a.y) / 2
            }
            { $_ -match "from" } {
                $str, $cname = ($_ -split " from ")
                $c = $nodes[$cname]
                $dx, $dy = [int[]]($str -split ",")
                if ($null -eq $c.x) { locate-node $instructions[$c.NodeName] }
                $node.x = $c.x + $dx
                $node.y = $c.y + $dy
            }
            Default { throw "Shouldn't get here :(" }
        }
    }

    $shovelDirection = $instructions["SHOVEL"]
    locate-node $shovelDirection

    "{0},{1}" -f $nodes["SHOVEL"].x, $nodes["SHOVEL"].y

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" "10185,13797"
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

