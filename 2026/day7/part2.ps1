
. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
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
    
function remove-equivelace {
    param($instructionA, $instructionB, $NodeNameA, $NodeNameB)
    $nodeA = $nodes[$NodeNameA]
    $nodeB = $nodes[$NodeNameB]
    if ($null -ne $nodeA.x -or $nodeA.nodename -eq "X") {
        $matchStr = "\b$($nodeB.NodeName)\b"
        $instructions | ? { $_.instruction -match $matchStr } | % {
            $_.instruction = $_.instruction -replace $matchStr, $nodeA.nodename
            $_.NodeNames[$_.NodeNames.indexOf($nodeB.nodename)] = $nodeA.nodename
        }
        $instructionB.complete = $true
    }
    else {
        $matchStr = "\b$($nodeA.NodeName)\b"
        $instructions | ? { $_.instruction -match $matchStr } | % {
            $_.instruction = $_.instruction -replace $matchStr, $nodeB.nodename
            $_.NodeNames[$_.NodeNames.indexOf($nodeA.nodename)] = $nodeB.nodename
        }
        $instructionA.complete = $true
    }
}

function CheckBetween-Equivelance {
    param($a, $b)

    if ($a.type -ne $b.type -or $a.type -ne "between") { return $false }

        
    [array]$mismatching = 0..2 | ? { $a.NodeNames[$_] -ne $b.NodeNames[$_] }
    if ($mismatching.count -eq 1) {
        return $a.NodeNames[$mismatching], $b.NodeNames[$mismatching]
    }

    if ($a.NodeNames[0] -ne $b.NodeNames[0]) {
        if ($a.NodeNames[1] -eq $b.nodenames[1] -and $a.NodeNames[2] -eq $b.nodenames[2] -or
            $a.NodeNames[1] -eq $b.nodenames[2] -and $a.NodeNames[2] -eq $b.nodenames[1]) {
            return $a.nodenames[0], $b.nodenames[0]
        }
        else {
            return $false
        }
    }        
        
    if ($a.NodeNames[2] -ne $b.NodeNames[1] -and $a.NodeNames[1] -eq $b.NodeNames[2]) {
        return $a.NodeNames[2], $b.NodeNames[1]
    }
    elseif ($a.NodeNames[1] -ne $b.NodeNames[2] -and $a.NodeNames[2] -eq $b.NodeNames[1]) {
        return $a.NodeNames[1], $b.NodeNames[2]
    }
}

#Reorder froms so the dx is always +ve, for use later
$instructions | ? { $_.type -eq "from" } | % {
    $parts = $_.instruction -split " "
    [int[]]$deltas = $parts[2] -split ","
    if ($deltas[0] -lt 0) {
        $parts[0], $parts[-1] = $parts[-1], $parts[0]
        $parts[2] = (-$deltas[0], - $deltas[1]) | % { ($_ -lt 0 ? "" : "+") + "$_" } | Join-String -Separator ","
        $_.NodeNames[0], $_.NodeNames[1] = $_.NodeNames[1], $_.NodeNames[0]
    }
    $_.instruction = $parts -join " "
}


#I'm also getting baited by:
#   TJRBR is +115,+138 from RWK
#   SRJ is -115,-138 from HJN
#
# THESE ARE REDUNDANT LINKS BETWEEN TWO "BETWEEN" NODES!
#       / b - d \
#  a - X         X - f
#       \ c - e /
# so A is linked to F by the offset of b-d

#Not sure if this occurs in the solution set, but this is something we could work through:
#   ABD is -1,-1 from DDD   or  DDD is -1,-1 from ABD
#   ABD is between DDD and BBB





function locate-node {
    param($direction)

    $INodes = $direction.NodeNames | % { $nodes[$_] }
        
    # We need only one unknown
    if ( ($INodes | ? { $null -eq $_.x }).count -ne 1 ) { return }

    switch ($direction.type) {
        "between" {
            $c, $a, $b = $INodes
            if ($null -eq $c.x) {
                $c.x = ($a.x + $b.x) / 2
                $c.y = ($a.y + $b.y) / 2
                validate-node $c
            }
            elseif ($null -eq $a.x) {
                $dx = $c.x - $b.x
                $dy = $c.y - $b.y
                $a.x = $c.x + $dx
                $a.y = $c.y + $dy
                validate-node $a
            }
            else {
                $dx = $c.x - $a.x
                $dy = $c.y - $a.y
                $b.x = $c.x + $dx
                $b.y = $c.y + $dy
                validate-node $b
            }
        }
        "from" {
            $dx, $dy = [int[]]((($_ -split " ")[-3]) -split ",")
            $a, $b = $INodes
            if ($null -eq $a.x) { 
                $a.x = $b.x + $dx
                $a.y = $b.y + $dy
                validate-node $a
            }
            else {
                $b.x = $a.x - $dx
                $b.y = $a.y - $dy
                validate-node $b
            }
        }
        Default { throw "Shouldn't get here :(" }
    }
    $direction.complete = $true
}

function Debug-Graph {
        
    $graph = ""
    foreach ($i in ($instructions | ? { !$_.Complete })) {
        foreach ($node in $i.NodeNames) {
            $DOTNodeName = "`"$($i.instruction)`""
            if ($nodes[$node].x) {
                $graph += "`t$node [style=filled, color=red];`n"
            }
            $graph += "`t$DOTNodeName -- $node;`n"
        }
    }

    "graph G{
            layout=sfdp;
            overlap=false;
            sep=`"+10`"
            edge [len=1.5];
        `n"+
    ($graph -join "`n") +
    "}" | Out-File -FilePath "$PSScriptRoot\vis.dot"

    dot -Tsvg "$PSScriptRoot\vis.dot" -o "$PSScriptRoot\vis.svg"
}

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
    
    foreach($node in $CaredAboutNodes){
        $script += "(declare-const {0}_x Real)" -f $node.NodeName
        $script += "(declare-const {0}_y Real)" -f $node.NodeName
        if($node.x){
            $script += "(assert (= {0}_x {1})" -f $node.NodeName,$node.x
            $script += "(assert (= {0}_y {1})" -f $node.NodeName,$node.y
        }
    }

    foreach($instruction in $CaredAboutInstructions){
        if($instruction.type -eq "from"){
            $dx,$dy = [int[]](($instruction.instruction -split " ")[2] -split ",")
            $script += "(assert (= {0}_x (+ {1}_x {2}) )" -f $instruction.NodeNames[0],$instruction.NodeNames[1],$dx
            $script += "(assert (= {0}_y (+ {1}_y {2}) )" -f $instruction.NodeNames[0],$instruction.NodeNames[1],$dy
        }
        else{
            $script += "(assert (= (* 2 {0}_x) (+ {1}_x {2}_x ) )" -f $instruction.NodeNames[0],$instruction.NodeNames[1],$instruction.NodeNames[2]
            $script += "(assert (= (* 2 {0}_y) (+ {1}_y {2}_y ) )" -f $instruction.NodeNames[0],$instruction.NodeNames[1],$instruction.NodeNames[2]
        }
    }

    $script += "(check-sat)"
    $script += "(get-value (X_x X_y))"

    $script -join "`n" | z3.exe -in
}

function validate-node{
    return

    param($node)
    if( ($node.x - [math]::Truncate($node.x)) -ne 0 -or
        ($node.y - [math]::Truncate($node.y)) -ne 0){
        write-host "Error! This point now has a fractional location..."
        $z
    }
}

# Rather than do this cleanly, lets just look over all instructions over and over
# Once we've found all nodes in an instruction, remove it from the list
$X = $nodes["X"]
$prevComplete = ($instructions | ? { $_.complete }).Count
while ($null -eq $X.x) {

    write-host "1 - Checking for ability to locate nodes with just simple logic"
    foreach ($instruction in $instructions.where({ !$_.complete })) {
        locate-node $instruction
    }

    # $equivelancyFound = $true
    # while ($equivelancyFound) {
    $equivelancyFound = $false
    #Check for instruction and hence node equivelency.
    #e.g.:
    #   VDQQCG is between PJ and CNNCJN
    #   VFQVSH is between PJ and CNNCJN
    #
    # Thus, VDQQCG is the same as VFQVSH; keep the first one (unless it's "X"), keep any coords,
    # and replace the other in all instructions
    write-host "2 - Checking for 'between' instruction equivelancy"
    $betweens = $instructions | ? { $_.type -eq "between" <#-and !$_.complete#> }
    for ($ai = 0; $ai -lt $betweens.Count; $ai++) {
        $a = $betweens[$ai]
        # if($a.complete){continue}
        for ($bi = $ai + 1; $bi -lt $betweens.Count; $bi++) {
            $b = $betweens[$bi]
            # if($b.complete){continue}

            $return = CheckBetween-Equivelance $a $b
            if ($return.count -ne 2) { continue }

            remove-equivelace $a $b $return[0] $return[1]
            $equivelancyFound = $true
        }
    }
    
    #Didn't think this'd happen, but is has:
    #   BRSB is +12,-379 from MPSSMV
    #   MMGJ is +12,-379 from MPSSMV
    write-host "3 - Checking for from instruction equivelancy (just a same position node mismatch, delta and other node are same)"
    foreach ($a in $instructions | ? { $_.type -eq "from" -and $_.complete -eq $false }) {
        foreach ($b in $instructions | ? { $_ -ne $a -and $_.type -eq "from" -and $_.complete -eq $false }) {
            if ($a.NodeNames[1] -eq $b.NodeNames[1]) {
                remove-equivelace $a $b $a.NodeNames[0] $b.NodeNames[0]
                $equivelancyFound = $true
            }
            elseif ($a.NodeNames[0] -eq $b.NodeNames[0]) {
                remove-equivelace $a $b $a.NodeNames[1] $b.NodeNames[1]
                $equivelancyFound = $true
            }
        }
    }

    #Check for parallel betweens/froms
    write-host "4 - Checking for 'tram tracks'"
    foreach ($rootBetween in ($instructions | ? { $_.type -eq "between" -and !$_.complete })) {
        #First, one node need to be located
        [array]$locatedNodes = $rootBetween.NodeNames | ? { $null -ne $nodes[$_].x }
        if ($locatedNodes.count -ne 1) { continue }
        $rootNode = $nodes[$locatedNodes[0]]
        [array]$unlocatedNodes = $rootBetween.NodeNames | ? { $null -eq $nodes[$_].x }

        #Second, each unlocated node need to be in the same position in a from instrction (since they all got polarised the same way)
        $possibleFroms = $instructions | ? { !$_.complete -and $_.type -eq "from" } | ? { $_.NodeNames -contains $unlocatedNodes[0] -or $_.NodeNames -contains $unlocatedNodes[1] }
        if ($possibleFroms.count -lt 2) { continue }
        if ($possibleFroms.count -gt 2) {
            $z #Fingers crossed this never happens?
        }
        $indexes = foreach ($from in $possibleFroms) {
            0..1 | ? { $from.NodeNames[$_] -in $unlocatedNodes } #Dangerous, might both be in one?
        }
        if ($indexes[0] -ne $indexes[1]) { continue }
            
        $BothDeltas = $possibleFroms | % { ($_.instruction -split " ")[2] }
                
        #Not required, since both points are always in "between".
        # if ($BothDeltas[0] -ne $BothDeltas[1]) { continue }
        $dx1, $dy1 = [int[]]($BothDeltas[0] -split ",")
        $dx2, $dy2 = [int[]]($BothDeltas[1] -split ",")
        $dx = ($dx1 + $dx2) / 2
        $dy = ($dy1 + $dy2) / 2
        $newX = $indexes[0] -eq 1 ? $rootNode.x + $dx : $rootNode.x - $dx
        $newY = $indexes[0] -eq 1 ? $rootNode.y + $dy : $rootNode.y - $dy
            
        $ParallelNodes = $possibleFroms | % { $_.NodeNames[($indexes[0] + 1) % 2] }
        #At this point we know the located node is also between next pair, just offset. Now check for a between that also used these two parallel nodes
        #Thus, the final remote node is offset from the root 
        [array]$possibleRemoteBetweens = $instructions | ? { !$_.complete -and $_.type -eq "between" } | ? { $_.NodeNames -contains $ParallelNodes[0] -and $_.NodeNames -contains $ParallelNodes[1] -and $_.NodeNames -notcontains $rootNode }
        foreach ($possibleRemoteBetween in $possibleRemoteBetweens) {
            if ($possibleRemoteBetween.nodeNames[1] -in $parallelNodes -and $possibleRemoteBetween.nodeNames[2] -in $parallelNodes) {
                $remoteNode = $possibleRemoteBetween.nodenames | ? { $_ -notin $ParallelNodes }
                $nodes[$remoteNode].x = $newX
                $nodes[$remoteNode].y = $newY
                validate-node $nodes[$remoteNode]
                $rootBetween.complete = $true
                $possibleFroms | % { $_.complete = $true }
                $possibleRemoteBetween.complete = $true
                $equivelancyFound = $true
            }
        }
    }
    # }

    $completed = ($instructions | ? { $_.complete }).Count
    write-host ("{0}/{1} completed" -f $completed, $instructions.Count) -ForegroundColor Yellow
    if ($completed -eq $prevComplete) {
        write-host "Stuck, generating graph"
        Debug-Graph
        Z3-Solver
        $z
    }
    $prevComplete = $completed
}


"{0},{1}" -f $X.x, $X.y

# }
# # Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" "10185,13797"
# $measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
# Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

