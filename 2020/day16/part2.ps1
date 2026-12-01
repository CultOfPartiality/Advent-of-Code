. "$PSScriptRoot\..\..\Unit-Test.ps1"
. "$PSScriptRoot\..\..\UsefulStuff.ps1"

#The following line is for development
$Path = "$PSScriptRoot/testcases/test2.txt"
$Path = "$PSScriptRoot/input.txt"

function Solution {
    param ($Path)

    $rawRules, $rawMyTicket, $rawTickets = (get-content $Path -Raw) -split ([System.Environment]::NewLine * 2)

    $rules = $rawRules -split [System.Environment]::NewLine | % {
        [PSCustomObject]@{
            Name       = ($_ -split ":")[0]
            Ranges     = ($_ -replace ".*: ", "" -split " or " | % { , @([int[]]($_ -split "-")) })
            FieldIndex = -1
        }
    }

    function ContainedIn-Ranges {
        param($value, $Ranges)

        foreach ($range in $Ranges) {
            if ($range[0] -le $value -and $value -le $range[1]) {
                return $true
            }
        }
        return $false
    }

    function Check-Ticket {
        param($ticket, $rules)

        foreach ($value in $ticket) {
            $invalid = $true
            :valueCheck
            foreach ($rule in $rules) {
                foreach ($range in $rule.Ranges) {
                    if ($range[0] -le $value -and $value -le $range[1]) {
                        $invalid = $false
                        break valueCheck
                    }
                }
            }
            if ($invalid) {
                return $false
            }
        }
        return $true
    }

    $myTicket = @( [int[]]( ($rawMyTicket -split [System.Environment]::NewLine)[1] -split ",") )
    $tickets = $rawTickets -split [System.Environment]::NewLine | select -skip 1 | % { , @([int[]]($_ -split ",")) }
    $validTickets = ($tickets | ? { Check-Ticket $_ $rules }) + , @($myTicket)


    #TODO Now for each field in order let it be any rule. Then loop and check each value, invalidating what rules could be for which spots

    $fields = $myTicket | % {
        , [System.Collections.Generic.HashSet[String]]$rules.Name
    }

    while ($fields | ? { $_.count -ne 1 }) {
        for ($ruleIndex = 0; $ruleIndex -lt $rules.Count; $ruleIndex++) {
            $rule = $rules[$ruleIndex]
            if ($rule.FieldIndex -ne -1) { continue }
            foreach ($ticket in $validTickets) {
                for ($i = 0; $i -lt $ticket.Count; $i++) {
                    if (! (ContainedIn-Ranges $ticket[$i] $rule.Ranges)) {
                        if ($fields[$i].Remove($rule.Name)) {
                            write-host "Field $i can't be $($rule.Name)"
                        }
                    }
                }
            }
        }
        for ($i = 0; $i -lt $fields.Count; $i++) {
            if ($fields[$i].count -eq 1) {
                $val = ([array]$fields[$i])[0]
                $rules.Where({ $_.Name -eq $val }) | % {
                    if ($_.FieldIndex -eq -1) {
                        Write-Host "Field $i is $val" -ForegroundColor Green
                    }
                    $_.FieldIndex = $i
                }
                for ($j = 0; $j -lt $fields.Count; $j++) {
                    if ($j -eq $i) { 
                        continue
                    }
                    $fields[$j].Remove($val) | Out-Null
                }
            }
        }
    }

    $rules | ? { $_.name -match "departure" } | % { $myTicket[$_.fieldIndex] } | Multiply-Array



}
$measuredTime = measure-command { $result = Solution "$PSScriptRoot\input.txt" }
Write-Host "Part 2: $result`nExecution took $($measuredTime.TotalSeconds)s" -ForegroundColor Magenta

