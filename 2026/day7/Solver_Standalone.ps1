function Z3-Solver {
    $script = @()

    $startNode = $nodes["X"]
    $CaredAboutNodes = @("X")
    $CaredAboutInstructions = @()

    $searchSpace = [System.Collections.Stack]::new()
    $searchSpace.push($startNode)

    while($searchSpace.count){
        $node = $searchSpace.pop()

        foreach($instruction in ($instructions | ?{!$_.complete -and $_ -notin $CaredAboutInstructions -and $_.NodeNames -contains $node.NodeName})){
            $CaredAboutInstructions += $instruction
            $instruction.NodeNames | ?{$_ -notin $CaredAboutNodes} | %{
                $CaredAboutNodes += $_
                $searchSpace.push($nodes[$_])
            }
        }
    }
    
    foreach($nodeName in $CaredAboutNodes){
		$node = $nodes[$nodeName]
        $script += "(declare-const {0}_x Real)" -f $node.NodeName
        $script += "(declare-const {0}_y Real)" -f $node.NodeName
        if($node.x){
            $script += "(assert (= {0}_x {1}))" -f $node.NodeName,$node.x
            $script += "(assert (= {0}_y {1}))" -f $node.NodeName,$node.y
        }
    }

    foreach($instruction in $CaredAboutInstructions){
        if($instruction.type -eq "from"){
            $dx,$dy = [int[]](($instruction.instruction -split " ")[2] -split ",")
            $script += "(assert (= {0}_x (+ {1}_x {2}) ))" -f $instruction.NodeNames[0],$instruction.NodeNames[1],$dx
            $script += "(assert (= {0}_y (+ {1}_y {2}) ))" -f $instruction.NodeNames[0],$instruction.NodeNames[1],$dy
        }
        else{
            $script += "(assert (= (* 2 {0}_x) (+ {1}_x {2}_x ) ))" -f $instruction.NodeNames[0],$instruction.NodeNames[1],$instruction.NodeNames[2]
            $script += "(assert (= (* 2 {0}_y) (+ {1}_y {2}_y ) ))" -f $instruction.NodeNames[0],$instruction.NodeNames[1],$instruction.NodeNames[2]
        }
    }

    $script += "(check-sat)"
    $script += "(get-value (X_x X_y))"

    $script -join "`n" | z3.exe -in
}

$Path = "$PSScriptRoot/input.txt"

# function Solution {
#     param ($Path)

write-host "Parsing instructions"
$nodes = @{}
$instructions = get-content $Path | % {
    # Setup all the nodes, not just the first in each instruction
    $nodeNames = @()
    $test = $_
    $a, $instruction = $_ -split " is "
    $nodeNames += $a
    switch ($instruction) {
        { $_ -match "between" } {
            $nodeNames += ($_ -split " ")[1, 3]
        }
        { $_ -match "from" } {
            $null, $b = ($_ -split " from ")
            $nodeNames += $b
        }
    }
    $nodeNames | ? { $_ -ne "" -and (!$nodes.ContainsKey($_)) } | % {
        $nodes[$_] = [PSCustomObject]@{
            NodeName = $_
            x        = $null
            y        = $null
        }
    }

    if ($_ -match " is at ") {
        $null, $stringCoords = $_ -split " is at "
        $node = $nodes[$nodeNames[0]]
        $node.x, $node.y = [int[]]($stringCoords -split ",")
    }
    else {
        [pscustomobject]@{
            NodeNames   = $nodeNames
            instruction = $_
            complete    = $false
            type        = ([regex]::match($_, "(between|from)")).Captures[0].Value
        }
    }
}


Z3-Solver