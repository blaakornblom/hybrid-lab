# Bilanadagbók

Einkenni → Afmörkun → Greining → Orsök → Lausn → Forvörn.
Allar færslur eru úr tilraunaumhverfinu (hybrid-lab).

---

## 1. DC01 komst ekki á internetið (2026-12-20)

**Einkenni:** `ping 1.1.1.1` og `Test-NetConnection 1.1.1.1 -Port 443`
á DC01 runnu út á tíma (`TcpTestSucceeded : False`), þótt IP-tala,
gátt og DNS væru rétt stillt (192.168.50.10 / 192.168.50.1).

**Afmörkun:** Ein vél, nýuppsett. NAT á hýsli var virkt (`Get-NetNat`,
`Active : True`), svo vandinn var hvorki í stillingum vélarinnar né í
því að NAT vantaði.

**Greining:** `Get-NetNeighbor -IPAddress 192.168.50.1` á hýslinum sýndi
**tvær** færslur fyrir sömu IP-tölu: eina á `vEthernet (LabNAT)` og aðra
á WLAN með MAC-tölu beinisins heima. `Get-NetIPAddress` staðfesti að
WLAN-tala hýsilsins var 192.168.50.125.

**Orsök:** Innra net prófunarumhverfisins (192.168.50.0/24) skaraðist
við heimanetið, sem notar sama netsvið. NAT gat ekki greint á milli
netanna tveggja.

**Lausn:** Færði LabNAT yfir á 10.50.0.0/24:
`Remove-NetNat`, `Remove-NetIPAddress`, síðan `New-NetIPAddress
10.50.0.1/24` og `New-NetNat -InternalIPInterfaceAddressPrefix
10.50.0.0/24` á hýsli; DC01 fékk 10.50.0.10 með gátt 10.50.0.1.
`Test-NetConnection 1.1.1.1 -Port 443` → `True`.

**Forvörn:** Athuga netsvið staðarnetsins (`Get-NetIPAddress`) áður en
innra net er hannað, og velja svið sem er ólíklegt að skarist
(t.d. 10.ehv.ehv.ehv).

**Lærdómur:** Athuga fyrst vistfang á heimanetinu og svo stilla upp netstillingar.

---

## 2. WIN11-01 fann ekki lénið (2026-12-20)

**Einkenni:** `nltest /dsgetdc:corp.yihu.is` → `ERROR_NO_SUCH_DOMAIN`;
`Add-Computer` → "The specified domain either does not exist or could
not be contacted".

**Afmörkun:** `Get-NetIPConfiguration` sýndi réttar stillingar
(10.50.0.20, gátt 10.50.0.1, DNS 10.50.0.10). Stillingarnar voru því
ekki vandinn.

**Greining:** `Test-NetConnection 10.50.0.10 -Port 53` →
`DestinationHostUnreachable`, þ.e. vélin fann ekki DC01 á staðarnetinu
yfirhöfuð. `Get-VMNetworkAdapter` á hýsli sýndi að WIN11-01 var tengd
**Default Switch** en DC01 **LabNAT**.

**Orsök:** WIN11-01 var tengd Default Switch við uppsetningu (til að fá
internet án DHCP á LabNAT) og var ekki færð yfir á LabNAT áður en föst
IP-tala var sett.

**Lausn:** `Connect-VMNetworkAdapter -VMName WIN11-01 -SwitchName LabNAT`.
Eftir það: `nltest` fann DC01 og `Add-Computer` tókst.

**Forvörn:** Greina á milli **stillingalags** (IP, gátt, DNS) og
**tengilags** (við hvaða sýndarrofa/net vélin er tengd). Réttar
stillingar duga ekki ef vélin er á röngu neti, eins og rétt IP-tala á
rangri netsnúru eða röngu VLAN.

**Lærdómur:** muna að setja vélar við rétta netið.

---

## 3. „Access is denied“ á PowerShell-skipunum (2026-12-20)

**Einkenni:** `New-NetIPAddress`, `Set-DnsClientServerAddress`,
`Rename-Computer`, `Remove-NetNat` og `Get-VMNetworkAdapter` skiluðu
„Access is denied“ / „You do not have the required permission“.

**Orsök:** PowerShell var ekki keyrt sem stjórnandi. Notandinn var í
stjórnendahópnum, en vegna UAC keyra forrit sjálfgefið með venjulegum
réttindum.

**Lausn:** Opna PowerShell með *Run as administrator* og staðfesta að
titillinn byrji á „Administrator:“.

**Forvörn:** Athuga réttindi áður en kerfisbreytingar eru gerðar, og
alltaf hvaða vél ég er á (`hostname`) áður en skipun er keyrð.

**Lærdómur:** þarf að opna skipanalínuna sem Admin.