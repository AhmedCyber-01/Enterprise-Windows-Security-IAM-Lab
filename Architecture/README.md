# Architecture

How the lab is put together: which machines exist, how the domain is organized, how access is decided, and how logs get to Splunk.

![Lab architecture](Architecture.svg)

---

## Machines and network

Everything runs as VirtualBox VMs on one laptop. All of them sit on a VirtualBox **internal network**, so they can reach each other but not my home network or the internet. I did that on purpose because later I generate failed logons and other noisy activity, and I didn't want any of it leaving the lab.

```mermaid
flowchart TB
    subgraph NET["VirtualBox internal network"]
        DC["<b>DC01</b><br/>Windows Server 2022<br/>AD DS, DNS, file shares<br/>192.168.10.10"]
        CL["<b>CLIENT01</b><br/>Windows 11<br/>DNS → 192.168.10.10"]
        SP["<b>Splunk</b><br/>Splunk Enterprise"]
    end
    CL <-->|"Kerberos logon<br/>Group Policy<br/>SMB file shares"| DC
    DC -->|"Security log via<br/>Universal Forwarder"| SP
```

| VM | OS | Role |
|---|---|---|
| DC01 | Windows Server 2022 | Domain controller for `corp.local`, DNS server, hosts the department shares |
| CLIENT01 | Windows 11 | Domain-joined workstation for testing logons and access |
| Splunk | Splunk Enterprise | Receives and indexes DC01's Security log |

The one setting that matters most here: **CLIENT01 uses DC01 as its DNS server.** The client finds the domain through DNS, and pointing it at my router instead was the first thing that broke (more in [01-Environment](../Documentation/01-Environment.md)).

---

## Domain layout

I kept the OUs flat: one per department at the top of the domain, plus two utility OUs.

```mermaid
flowchart TB
    D["corp.local"]
    D --> HR["HR"]
    D --> FIN["Finance"]
    D --> IT["IT"]
    D --> SAL["Sales"]
    D --> GRP["Groups<br/><i>all 9 security groups</i>"]
    D --> DIS["Disabled Users<br/><i>offboarded accounts</i>"]
    HR --> U1["priya.sharma"]
    FIN --> U2["arjun.mehta"]
    IT --> U3["rohit.verma"]
    SAL --> U4["sneha.rao"]
```

- **Department OUs** hold that department's users. If I want to apply a Group Policy to just one team, there's already a place to link it.
- **Groups** holds every security group in one spot, so I don't have to hunt through departments to find them.
- **Disabled Users** is where offboarded accounts go. They're kept (disabled, no group memberships) instead of deleted, so their history is still there if anyone needs to look back.

Screenshot from ADUC: [ou-structure.png](../Screenshots/AD/ou-structure.png)

---

## How access is decided

The rule I followed everywhere: **permissions go to groups, users go into groups.** No user is ever put directly on a folder's permission list.

```mermaid
flowchart LR
    U["User<br/>priya.sharma"] -->|member of| G["Security group<br/>HR_Read"]
    G -->|granted Read on| S["HR share<br/>on DC01"]
```

So when someone changes department, I move them between groups and their access follows. I never have to go back and edit folder permissions. Full group list and permission matrix: [03-RBAC](../Documentation/03-RBAC.md).

---

## How logging works

```mermaid
flowchart LR
    A["Something happens<br/>(logon, new user,<br/>group change)"] --> B["Audit policy<br/>(GPO) says<br/>record it"]
    B --> C["DC01 Windows<br/>Security log"]
    C --> D["Splunk Universal<br/>Forwarder"]
    D --> E["Splunk<br/>search + detections"]
```

1. Audit policy, pushed through Group Policy, tells DC01 which actions to record.
2. Those actions land in DC01's Security log as events (4720 for a new user, 4625 for a failed logon, and so on).
3. The Universal Forwarder on DC01 sends the log to Splunk.
4. In Splunk I search the events and run detections against them.

Without step 1, nothing interesting gets logged. Without step 3, I'd be stuck clicking through Event Viewer on the DC.

---

## Why I made these choices

| Choice | Reason |
|---|---|
| One DC | Enough to learn AD properly without also debugging replication. A second DC is on my list. |
| Flat department OUs | Matches how a small company would organize things, and gives Group Policy a clear target. |
| Groups in their own OU | Easier to find and manage than scattering them across departments. |
| Internal network only | I'm generating failed logons and other suspicious activity on purpose. It stays in the lab. |
| Splunk on its own VM | The log server shouldn't live on the machine it's watching. |

---

## What I'd add next

- A second workstation, to see what lateral movement between machines looks like in the logs
- Forward CLIENT01's logs too, not only DC01's
- Sysmon on both machines for process and network detail
