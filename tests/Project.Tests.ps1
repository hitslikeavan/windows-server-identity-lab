Describe 'Domain lab' {
    It 'plans the parent before its children without contacting AD' {
        $plan=@(& "$PSScriptRoot/../scripts/New-LabStructure.ps1")
        if ($plan.Count -ne 9 -or $plan[1].Name -ne 'West' -or $plan[2].Path -notlike 'OU=West,*') { throw 'Wrong order' }
    }
    It 'checks a positive user and a negative control' {
        $r=& "$PSScriptRoot/../scripts/Get-PolicyScope.ps1"
        if ($r[0].Result -ne 'Expected' -or $r[1].Scope -ne 'Group filter') { throw 'Filtering failure' }
    }
    It 'separates link location from permissions' {
        $r=& "$PSScriptRoot/../scripts/Get-PolicyScope.ps1"
        if ($r[2].Scope -ne 'Different OU' -or $r[3].Scope -ne 'GPO rights') { throw 'Wrong scope' }
    }
    It 'keeps a missing report separate from unexpected behavior' {
        $r=& "$PSScriptRoot/../scripts/Get-PolicyScope.ps1"
        if ($r[4].Result -ne 'Investigate' -or $r[5].Result -ne 'Collect RSoP') { throw 'False success' }
    }
}
