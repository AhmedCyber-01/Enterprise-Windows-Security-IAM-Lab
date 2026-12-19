# Architecture

This page explains how the lab is put together: what machines exist, how the domain is organized, and how logs get from the domain controller into Splunk.

The editable diagram lives in `Network-Diagram.drawio` and the exported image is `Architecture.png`. Everything below is a text version so you can follow along without opening anything else.

---

## The big picture

Everything runs on one host machine in VirtualBox. There are three VMs:

| VM | OS | Role |
|---|---|---|
| **DC01** | Windows Server 2022 | Domain controller for `corp.local` (AD DS, DNS) |
| **CLIENT01** | Windows 11 | Domain-joined workstation, used to test logins, permissions and attacks |
| **Splunk** | Splunk Enterprise | Collects and searches logs forwarded from DC01 |

All three sit on the same internal VirtualBox network, so they can talk to each other but aren't exposed to my home network.

```
                    ┌──────────────────────────────┐
                    │        VirtualBox Host       │
                    │                              │
                    │   Internal network (lab only)│
                    └──────────────┬───────────────┘
                                   │
        ┌──────────────────────────┼──────────────────────────┐
        │                          │                          │
┌───────▼────────┐        ┌────────▼────────┐        ┌────────▼────────┐
│     DC01       │        │    CLIENT01     │        │     Splunk      │
│ Win Server 2022│◄──────►│   Windows 11    │        │  Log collection │
│ AD DS + DNS    │ auth / │ joined to       │        │  + search       │
│ corp.local     │ GPO    │ corp.local      │        │                 │
└───────┬────────┘        └─────────────────┘        └────────▲────────┘
        │                                                     │
        │        Security event logs (Universal Forwarder)    │
        └─────────────────────────────────────────────────────┘
```

---

## Domain and OU structure

I built the OU structure first and diagrammed it afterward. Each department gets its own OU, and each OU holds its own users and security groups. Keeping departments separate makes it way easier to apply Group Policy and permissions per team.

```
corp.local
│
├── HR
│   ├── Users
│   └── Groups
│       └── HR-Staff
│
├── Finance
│   ├── Users
│   └── Groups
│       └── Finance-Staff
│
├── IT
│   ├── Users
│   └── Groups
│       └── IT-Admins
│
└── Sales
    ├── Users
    └── Groups
        └── Sales-Staff
```

> The group names above are the naming pattern I used. Check AD Users and Computers for the exact names if you're comparing against my scripts.

---

## How access is controlled (RBAC)

The basic rule: **permissions go to groups, never directly to users.**

```
User  ──►  Security Group  ──►  NTFS permissions on a shared folder
```

So if someone moves from Sales to Finance, I just change their group membership. I don't have to hunt down every folder they had access to. This is the same role-based access control idea real companies use, just at a much smaller scale.

---

## How logging works

1. DC01 generates Windows Security events (logons, failed logons, account changes, group membership changes, etc.).
2. The Splunk Universal Forwarder on DC01 ships those events to the Splunk server.
3. In Splunk, I search the logs and run detection rules mapped to MITRE ATT&CK techniques.

```
DC01 Security Log ──► Universal Forwarder ──► Splunk ──► Searches + detections
```

This is the part that turns the lab from "I set up AD" into "I can actually see what's happening in AD," which is the stuff a SOC role cares about.

---

## Why it's built this way

- **One domain, one DC.** Enough to learn AD without the extra headache of replication between multiple DCs.
- **Department OUs.** Mirrors how a small company would actually organize things and gives Group Policy something real to target.
- **Isolated network.** I'm generating attack activity on purpose, so it stays off my home network.
- **Splunk on its own VM.** Keeps the log server separate from the thing being monitored, like it would be in a real environment.

---

## What I'd add next

- A second client so I can test lateral movement between workstations
- Forwarding logs from CLIENT01 too, not just the DC
- Sysmon on both machines for more detailed process and network events
