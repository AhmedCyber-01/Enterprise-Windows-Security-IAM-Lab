# 01 - Environment Setup

[← Back to README](../README.md) · Next: [02 - Active Directory →](02-ActiveDirectory.md)

The goal for this step was simple: get a domain controller running, get a Windows 11 machine joined to it, and log in as a domain user. It took longer than expected because of one DNS setting.

---

## The VMs

| VM | Role | OS |
|---|---|---|
| DC01 | Domain controller, DNS | Windows Server 2022 |
| CLIENT01 | Domain workstation | Windows 11 |
| Splunk | Log collection | Splunk Enterprise |

- **DC01 IP:** `192.168.10.10`

- **Domain:** `corp.local`
- **Network:** VirtualBox internal network (lab machines can see each other, nothing else can see them)

---

## What I did

1. Installed Windows Server 2022 on a VM, renamed it `DC01`, and gave it the IP `192.168.10.10`.
2. Added the **Active Directory Domain Services** role and promoted the server to a domain controller in a new forest, `corp.local`. This also installs DNS on the same box.
3. Installed Windows 11 on a second VM and named it `CLIENT01`.
4. Tried to join CLIENT01 to `corp.local`. **This failed** (see below).
5. Fixed DNS on the client, joined the domain, rebooted.
6. Logged in on CLIENT01 with a domain account to confirm it worked.

---

## The problem: domain join failed

The first join attempt failed with a DNS error.

The cause: CLIENT01 was using my router as its DNS server. The router has no idea what `corp.local` is, so the client couldn't find a domain controller at all.

```mermaid
sequenceDiagram
    participant C as CLIENT01
    participant R as Router DNS
    participant D as DC01 DNS
    Note over C,R: Before the fix
    C->>R: Where is the DC for corp.local?
    R-->>C: Never heard of it
    Note over C: Join fails
    Note over C,D: After pointing DNS at 192.168.10.10
    C->>D: Where is the DC for corp.local?
    D-->>C: DC01 (192.168.10.10)
    C->>D: Join domain
    D-->>C: Welcome to corp.local
```

**Fix:** I set CLIENT01's DNS server manually to `192.168.10.10` (DC01). After that, the join went through on the first try.

---

## Takeaway

Clients find domain controllers through DNS records that live on the DC's DNS server. If a client asks the wrong DNS server, AD basically doesn't exist for it. Since then, whenever I read about a "weird AD problem" online, I check DNS first. Surprisingly often, that's the answer.
