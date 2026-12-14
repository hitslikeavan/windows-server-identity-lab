#requires -Version 5.1
# A single exact OU link with group filtering. This is a lab model, not an RSoP engine.
[CmdletBinding()]
param([string]$Path="$PSScriptRoot/../examples/scope.csv",[string]$LinkedOU='Users/West')
$ErrorActionPreference='Stop'
foreach ($r in (Import-Csv -LiteralPath $Path)) {
    if (!$r.Account -or !$r.UserOU -or $r.GroupEligible -notin 'Yes','No' -or
        $r.ReadApply -notin 'Yes','No' -or $r.Observed -notin 'Applied','Absent','Unknown') { throw 'Incomplete evidence.' }
    $reason=if ($r.UserOU -ne $LinkedOU) {'Different OU'}
        elseif ($r.GroupEligible -ne 'Yes') {'Group filter'}
        elseif ($r.ReadApply -ne 'Yes') {'GPO rights'}
        else {'In scope'}
    $expected=if ($reason -eq 'In scope') {'Applied'} else {'Absent'}
    $state=if ($r.Observed -eq 'Unknown') {'Collect RSoP'}
        elseif ($r.Observed -eq $expected) {'Expected'}
        else {'Investigate'}
    [pscustomobject]@{Account=$r.Account;Scope=$reason;Observed=$r.Observed;Result=$state}
}
