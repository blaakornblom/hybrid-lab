# Dagbók

## 2026-12-20
Gert:      Las M0 (heildarmynd). Virkjaði Hyper-V á Windows 11 Pro,
           færði geymslu sýndarvéla á D:, bjó til innra netið LabNAT
           (192.168.50.0/24) með NAT. Sótti ISO fyrir Windows 11 Enterprise
           og Windows Server 2025.
Lærdómur:  Breytingar á aðgöngum og reikningum eiga að eiga sér stað í AD í staðinn fyrir Entra ID.
Næst:      Setja upp DC01 og gera hann að lénsstjóra (V1).

## 4. Breyta `$base` var ekki leyst upp í slóð

**Einkenni:** `New-ADOrganizationalUnit` skilaði villunni
`The object name has bad syntax`. Í villuskilaboðunum stóð
`OU=Notendur,OU=_Fyrirtaeki,$base` — bókstaflega með `$base`.

**Orsök:** Ég notaði einfaldar gæsalappir `'...'`. Í PowerShell eru
breytur aðeins leystar upp innan tvöfaldra gæsalappa `"..."`.

**Lausn:** Skipti yfir í `"OU=_Fyrirtaeki,$base"`.

**Lærdómur:** `"` á að nota í staðinn fyrir `'` í Powershell umhverfinu.

## 5. Rangt UPN á notanda

**Einkenni:** `prof.throun1` fékk UPN-ið `prof.throun@corp.yihu.is`
(vantaði `1`), svo SamAccountName og UPN pössuðu ekki saman.

**Orsök:** Gleymdi að breyta einum stað þegar ég afritaði fyrri skipun.

**Lausn:**
```powershell
Set-ADUser prof.throun1 -UserPrincipalName "prof.throun1@corp.yihu.is"
```

**Af hverju skiptir þetta máli:** UPN verður innskráningarnafnið í
Entra ID eftir samstillingu. Ósamræmi veldur ruglingi og villum síðar.

**Lærdómur:** ekki gleyma að setja UPN alveg eins og notandanafnið.

## 6. Venjulegur notandi kemst ekki inn í gegnum Enhanced Session

**Einkenni:** Innskráning sem `CORP\prof.fjarmal1` á WIN11-01 gaf:
„To sign in remotely, you need the right to sign in through Remote
Desktop Services.“ Lykilorðið var rétt.

**Orsök:** Enhanced Session í Hyper-V notar RDP. Venjulegir notendur
eru ekki í hópnum Remote Desktop Users og hafa því ekki þann rétt.

**Lausn:** Slökkti á Enhanced Session (`View → Enhanced session`) og
skráði inn í grunnham. Ég veitti notandanum **ekki** RDP-rétt, til að
halda lágmarksheimildum.

**Lærdómur:** þetta bara ehv að VM hlutinum.