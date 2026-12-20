# hybrid-lab

A personal hybrid identity lab (on-premises AD, Entra ID,
Intune, Microsoft 365) built from scratch to learn day-to-day
Microsoft system administration. All users are test accounts.

## Um verkefnið
Verkefnið hófst í desember 2026, eftir viðtal fyrir starf í kerfisstjórn,
þar sem ég sá að mikilvægast væri dagleg stjórnun á Active Directory,
Entra ID, Intune og Microsoft 365. Markmiðið er að læra þetta með því að
byggja og reka eigið umhverfi. Framvindan er skráð dag frá degi í
[LEARNING.md](LEARNING.md).

## Arkitektúr
```mermaid
flowchart LR
  AD["Staðbundið AD<br/>DC01 · DNS · GPO"] -->|Cloud Sync, PHS| ENTRA["Entra ID<br/>MFA · Conditional Access"]
  ENTRA --> M365["Microsoft 365<br/>Exchange · Teams · SharePoint"]
  ENTRA --> INTUNE["Intune<br/>samræmi · stillingar · forrit"]
  INTUNE --> PC["WIN11-01 / WIN11-02"]
  AD -->|GPO| PC
```

Net: Hyper-V, innra net `192.168.50.0/24` (LabNAT), gátt 192.168.50.1.

## Kunnátta: í byrjun og núna
| Svið                         | Í byrjun (20. des. 2026) | Núna | ummæli |
|------------------------------|--------------------------|------|--------|
| Active Directory og GPO      |                   |      |        |
| DNS í léni                   |                   |      |        |
| Samstilling við Entra ID     |                   |      |        |
| Conditional Access og MFA    |                   |      |        |
| Intune                       |                   |      |        |
| Exchange Online / M365       |                   |      |        |
| Bilanaleit                   |                   |      |        |
| PowerShell / Graph / Pester  |                   |      |        |

## Fyrirvari
Prófunarumhverfi með prófunarnotendum, ekki rekstrarumhverfi.
Engin lykilorð eða auðkenni tenants eru í geymslunni.