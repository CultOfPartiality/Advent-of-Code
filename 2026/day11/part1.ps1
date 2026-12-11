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

    [int64]$acc = 2026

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
    $acc
}
Unit-Test  ${function:Solution} "$PSScriptRoot/testcases/test1.txt" 3545
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 1: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

