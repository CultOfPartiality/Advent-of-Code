. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test1.txt"

function Solution {
    param ($Path)

    enum OpTypes {
        Add = 0
        Sub = 1
    }

    $ops = get-content $Path | % {
        $parts = $_ -split " "
        $op = [PSCustomObject]@{
            op            = 0
            val           = 0
            isConditional = $false
            comparisson   = ""
            compValue     = 0
        }
    
        if ($parts[2] -eq "acc") {
            $op.op = [OpTypes]::Add
            $op.val = [int64]$parts[4]
        }
        else {
            $op.op = [OpTypes]::Sub
            $op.val = [int64]$parts[2]
        }

        if ($parts[5]) {
            $op.isConditional = $true
            $op.comparisson = $parts[7]
            $op.compValue = [int64]$parts[8]
        }
        $op
    }

    function split-range {
        param($range, $comp, $splitValue)
        #Returns two ranges, one of the values that do meet the comparision, and one that don't
        $min, $max = $range
    
        if ($min -lt $splitValue -and $splitValue -lt $max) {
            $valid = $comp -eq ">" ? @(($splitValue + 1), $max) : @($min, ($splitValue - 1))
            $invalid = $comp -eq ">" ? @($min, $splitValue) : @($splitValue, $max)
            return $valid, $invalid
        }
        elseif ($splitValue -lt $min) {
            $valid = $comp -eq ">" ? @($min, $max) : @()
            $invalid = $comp -eq ">" ? @() : @($min, $max)
            return $valid, $invalid
        }
        elseif ($max -lt $splitValue) {
            $valid = $comp -eq ">" ? @() : @($min, $max)
            $invalid = $comp -eq ">" ? @($min, $max) : @()
            return $valid, $invalid
        }
        elseif ($splitValue -eq $min) {
            if ($min -eq $max) {
                $valid = @()
                $invalid = @($min, $max)
            }
            else {
                $valid = $comp -eq ">" ? @(($min + 1), $max) : @()
                $invalid = $comp -eq ">" ? @($min, $min) : @($min, $max)
            }
            return $valid, $invalid
        }
        elseif ($splitValue -eq $max) {
            if ($min -eq $max) {
                $valid = @()
                $invalid = @($min, $max)
            }
            else {
                $valid = $comp -eq ">" ? @() : @($min, ($max - 1))
                $invalid = $comp -eq ">" ? @($min, $max) : @($max, $max)
            }
            return $valid, $invalid
        }
        throw "Error, unhandled case"
    }

    # Work in ranges
    [System.Collections.Generic.List[object]]$accs = @(, @(2026, 2026))

    for ($opIndex = $ops.Count - 1; $opIndex -ge 0; $opIndex--) {
        $op = $ops[$opIndex]

        if (!$op.isConditional) {
            for ($j = 0; $j -lt $accs.Count; $j++) {
                $accs[$j] = 0..1 | % { $op.op -eq [OpTypes]::Add ? $accs[$j][$_] - $op.val : $op.val - $accs[$j][$_] } | sort
            }
            continue #No merge should be needed?
        }

        #Else perform the action in reverse first on a copy, then check if the condition is met. Keep the copy that matches the condition
        #We might need to split the ranges
        $endCount = $accs.Count
        for ($accIndex = 0; $accIndex -lt $endCount; $accIndex++) {
            $acc = $accs[$accIndex]

            $ifWeDidTheOp = 0..1 | % { $op.op -eq [OpTypes]::Add ? $acc[$_] - $op.val : $op.val - $acc[$_] } | sort
    
            # For ranges that we did operate on, remove any part that doesn't meet the condition
            $ifWeDidTheOp, $null = split-range $ifWeDidTheOp $op.comparisson $op.compValue
            # if ($ifWeDidTheOp) { , $ifWeDidTheOp }
    
            # For ranges that we didn't operate on, remove any part that would have met the condition
            $null, $ifWeDontTheOp = split-range $acc $op.comparisson $op.compValue
            # if ($ifWeDontTheOp) { , $ifWeDontTheOp }
            if ($ifWeDidTheOp -and $ifWeDontTheOp) {
                $accs[$accIndex] = $ifWeDidTheOp
                $accs.Add($ifWeDontTheOp)
            }
            elseif ($ifWeDidTheOp) { $accs[$accIndex] = $ifWeDidTheOp }
            elseif ($ifWeDontTheOp) { $accs[$accIndex] = $ifWeDontTheOp }
            else {
                $accs.RemoveAt($accIndex)
                $endCount--
            }
        }
        write-host "Operation $opIndex complete, $($accs.count) ranges before merge | " -NoNewline

        # Single pass range merging
        if ($accs.count -gt 1) {
            $sorted = $accs | sort { $_[0] }, { $_[1] }
            $accs = [System.Collections.Generic.list[object]]::new()
            $current = $sorted[0]
            for ($i = 1; $i -lt $sorted.Count; $i++) {
                $next = $sorted[$i]
                if ($next[0] -le $current[1] + 1) {
                    if ($next[1] -gt $current[1]) { $current[1] = $next[1] }
                }
                else {
                    $accs.add($current)
                    $current = $next
                }
            }
            $accs.add($current)
        }

        write-host "$($accs.count) ranges after merge"
    }

    function check-number {
        param($acc)
    
        foreach ($op in $ops) {
            if ($op.isConditional) {
                if ($op.comparisson -eq ">") {
                    if ($acc -le $op.compValue) { continue }
                }
                else {
                    if ($acc -ge $op.compValue) { continue }
                }
            }
            if ($op.op -eq [OpTypes]::Add) {
                $acc += $op.val
            }
            else {
                $acc = $op.val - $acc
            }
        }
        return $acc
    }

    #Return the count of valid number
    $accs | % { $_[1] - $_[0] + 1 } | Sum-Array

}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 40
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta
if($result -ge 203297646294054){write-host "Too high!" -ForegroundColor Red} 