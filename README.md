# Enterprise Windows Security & IAM Lab

![Windows Server 2022](https://img.shields.io/badge/Windows_Server-2022-0078D6?logo=windows&logoColor=white)
![Windows 11](https://img.shields.io/badge/Client-Windows_11-0078D6?logo=windows11&logoColor=white)
![Active Directory](https://img.shields.io/badge/Active_Directory-corp.local-2b579a)
![PowerShell](https://img.shields.io/badge/PowerShell-automation-5391FE?logo=powershell&logoColor=white)
![MITRE ATT&CK](https://img.shields.io/badge/MITRE_ATT%26CK-mapped-red)

A small Active Directory environment I built from scratch in VirtualBox to learn how identity and access actually work inside a Windows company network: creating users, controlling who can open which folder, enforcing password rules, and seeing all of it show up in the Windows Security log.

I'm a recent CS grad moving into security, and I wanted something more real than reading about AD. Everything in this repo is from my own build, including the parts that broke.

---

## What's in the lab

```mermaid
flowchart LR
    subgraph VB["VirtualBox host (internal network, no internet exposure)"]
        DC["DC01<br/>Windows Server 2022<br/>AD DS + DNS<br/>192.168.10.10"]
        CL["CLIENT01<br/>Windows 11<br/>joined to corp.local"]
    end
    CL -- "logons, Group Policy,<br/>file share access" --> DC
```

| Machine | OS | What it does |
|---|---|---|
| **DC01** | Windows Server 2022 | Domain controller and DNS server for `corp.local`. Also hosts the department file shares. |
| **CLIENT01** | Windows 11 | Domain-joined workstation. I log in here as different test users to check what they can and can't reach. |

More detail on how it fits together: [Architecture](Architecture/README.md)

---

## What I built

- **A working domain.** Promoted DC01 to a domain controller for `corp.local` and joined a Windows 11 client to it (after a DNS problem I explain in the docs).
- **A company-style OU layout.** One OU per department (HR, Finance, IT, Sales), plus a `Groups` OU and a `Disabled Users` OU for offboarded accounts.
- **Role-based access control.** Nine security groups like `HR_Read` and `Finance_Modify`. Folder permissions go to groups, never to individual users.
- **Least privilege, tested.** Logged in as each test user and tried to open every share. That's how I caught a leftover `Authenticated Users` permission I would've missed otherwise.
- **The full user lifecycle.** Onboarding, department changes, and offboarding, done by hand first and then scripted in PowerShell.
- **Group Policy.** Password rules, account lockout, a stricter fine-grained password policy for admins, and audit policy.
- **Auditing.** Generated and verified the key Security events (4720, 4625, 4740, 4728 and others) myself in Event Viewer.
- **MITRE ATT&CK mapping.** Mapped what I built and the events I verified to the attacker techniques they defend against or would record.

---

## Access results at a glance

These come from logging in on CLIENT01 as each user and trying the shares myself.

| Test | Expected | Result |
|---|---|:---:|
| HR user opens the HR share | Allowed (read) | ✅ |
| HR user opens the Finance share | Denied | ✅ Denied |
| HR_Read user tries to delete a file | Denied | ✅ Denied |
| Finance user tries to modify the HR share | Denied | ✅ Denied |
| Sales user opens the IT share | Denied | ✅ Denied (after a fix, see [doc 04](Documentation/04-LeastPrivilege.md)) |
| IT_Admin opens all four shares | Full access | ✅ |

<p align="center">
  <img src="Screenshots/LeastPrivilege/hr-user-finance-denied.png" width="48%" alt="HR user can read the HR share but is denied on Finance">
  <img src="Screenshots/LeastPrivilege/it-admin-all-shares.png" width="48%" alt="IT admin can open all four shares">
</p>

---

## Documentation

I wrote up each part in the order I built it.

| # | Topic | What's covered |
|---|---|---|
| 01 | [Environment setup](Documentation/01-Environment.md) | VMs, network, domain join, and the DNS issue that blocked it |
| 02 | [Active Directory](Documentation/02-ActiveDirectory.md) | Promoting the DC, OU design, users and naming |
| 03 | [RBAC](Documentation/03-RBAC.md) | The nine security groups and how folder permissions map to them |
| 04 | [Least privilege](Documentation/04-LeastPrivilege.md) | Testing every user against every share, and the permission I almost missed |
| 05 | [User lifecycle](Documentation/05-UserProvisioning.md) | Onboarding, role changes, offboarding, and the offboarding mistake I made |
| 06 | [Group Policy](Documentation/06-GroupPolicy.md) | Password, lockout and audit policy |
| 07 | [Windows auditing](Documentation/07-Auditing.md) | Which Event IDs each action produces, verified in Event Viewer |
| 08 | [MITRE ATT&CK mapping](Documentation/08-MITRE-Mapping.md) | How the lab's controls and logged events line up with real attacker techniques |

Also worth reading: [Lessons learned](LessonsLearned.md), the things that cut across the whole project.

---

## PowerShell scripts

| Script | What it does |
|---|---|
| [`CreateGroups.ps1`](PowerShell/CreateGroups.ps1) | Creates the nine RBAC groups in the `Groups` OU (skips any that already exist) |
| [`CreateUsers.ps1`](PowerShell/CreateUsers.ps1) | Bulk-creates users from a CSV into the right department OU |
| [`ProvisionUser.ps1`](PowerShell/ProvisionUser.ps1) | Onboards one new hire and adds them to the right group |
| [`DisableUser.ps1`](PowerShell/DisableUser.ps1) | Offboards a user: strips group memberships, disables, moves to `Disabled Users` |

How to run them: [PowerShell/README.md](PowerShell/README.md)

---

## Repo layout

```text
├── Architecture/        Diagram + explanation of how the lab is wired
├── Documentation/       Step-by-step write-ups (01–08)
├── PowerShell/          Automation scripts + example CSV
├── Screenshots/         Proof from the real build, grouped by topic
└── LessonsLearned.md    The bigger takeaways
```

---

## Skills this shows

Active Directory administration · OU and group design · RBAC and NTFS/share permissions · least privilege testing · identity lifecycle (joiner/mover/leaver) · Group Policy and fine-grained password policies · Windows Security event auditing · MITRE ATT&CK mapping · PowerShell automation · troubleshooting DNS and GPO problems

---

## What I'd add next

- A second domain controller to learn replication and what happens when one DC goes down
- Sysmon on both machines for process-level detail
- Send the logs to a SIEM (Splunk or Elastic) and turn the ATT&CK mapping into real detection rules
- A second workstation to practice spotting lateral movement

---

*Built and documented by [Ahmed Mohammed](https://v0-ahmedportfolio.vercel.app/). All usernames, IPs and passwords here are lab-only.*
