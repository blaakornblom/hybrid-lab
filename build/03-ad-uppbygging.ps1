# V1: OU-gerðin, AGDLP, sameiginleg mappa og GPO
# Keyrt á DC01 sem CORP\Administrator
$base = "DC=corp,DC=yihu,DC=is"
$f    = "OU=_Fyrirtaeki,$base" # tilgreinir rótina

# OU
New-ADOrganizationalUnit -Name "_Fyrirtaeki" -Path $base
"Notendur","Tolvur","Hopar","Thjonustuadgangar" | ForEach-Object { New-ADOrganizationalUnit -Name $_ -Path $f } # soldið lambda for loop
"Fjarmal","Throun","Stjornendur" | ForEach-Object { New-ADOrganizationalUnit -Name $_ -Path "OU=Notendur,$f" }
"Fartolvur","Profun" | ForEach-Object { New-ADOrganizationalUnit -Name $_ -Path "OU=Tolvur,$f" }
Get-ADComputer WIN11-01 | Move-ADObject -TargetPath "OU=Profun,OU=Tolvur,$f"
# færi WIN11-01 út úr computers ílátinu yfir í Prófun\Tölvur\_Fyrirtæki

# Notendur með lykilorð slegið inn en ekki vistað hér
$pw = Read-Host "Lykilorð fyrir prófnotendur" -AsSecureString
New-ADUser -Name "prof.fjarmal1" -SamAccountName "prof.fjarmal1" -UserPrincipalName "prof.fjarmal1@corp.yihu.is" -Path "OU=Fjarmal,OU=Notendur,$f" -AccountPassword $pw -Enabled $true
New-ADUser -Name "prof.throun1"  -SamAccountName "prof.throun1"  -UserPrincipalName "prof.throun1@corp.yihu.is"  -Path "OU=Throun,OU=Notendur,$f"  -AccountPassword $pw -Enabled $true

# AGDLP
$hopar = "OU=Hopar,$f"
New-ADGroup -Name "GG-Fjarmal" -GroupScope Global -GroupCategory Security -Path $hopar
New-ADGroup -Name "GG-Throun"  -GroupScope Global -GroupCategory Security -Path $hopar # gæti notað lykkju en nennti ekki samt
New-ADGroup -Name "DL-Fjarmal-Mappa-RW" -GroupScope DomainLocal -GroupCategory Security -Path $hopar # búa til security hóp
Add-ADGroupMember "GG-Fjarmal" -Members "prof.fjarmal1"
Add-ADGroupMember "GG-Throun"  -Members "prof.throun1"
Add-ADGroupMember "DL-Fjarmal-Mappa-RW" -Members "GG-Fjarmal"

# Sameiginleg mappa: deilingarheimildir
New-Item -Path "C:\Gogn\Fjarmal" -ItemType Directory
New-SmbShare -Name "Fjarmal" -Path "C:\Gogn\Fjarmal" -FullAccess "CORP\Domain Admins" -ChangeAccess "CORP\DL-Fjarmal-Mappa-RW"
icacls "C:\Gogn\Fjarmal" /grant "CORP\DL-Fjarmal-Mappa-RW:(OI)(CI)M"
icacls "C:\Gogn\Fjarmal" /inheritance:d
icacls "C:\Gogn\Fjarmal" /remove:g "BUILTIN\Users"

# GPO hlutir
# GPO NR 1
New-GPO -Name "GPO-Tolvur-Skjalaesing" -Comment "Laesir tolvu eftir 15 min"
Set-GPRegistryValue -Name "GPO-Tolvur-Skjalaesing" -Key "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System" -ValueName "InactivityTimeoutSecs" -Type DWord -Value 900
New-GPLink -Name "GPO-Tolvur-Skjalaesing" -Target "OU=Tolvur,$f"

# NR2
New-GPO -Name "GPO-Notendur-Takmarkanir" -Comment "Lokar stjornbordi fyrir notendur"
Set-GPRegistryValue -Name "GPO-Notendur-Takmarkanir" -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -ValueName "NoControlPanel" -Type DWord -Value 1
New-GPLink -Name "GPO-Notendur-Takmarkanir" -Target "OU=Notendur,$f"