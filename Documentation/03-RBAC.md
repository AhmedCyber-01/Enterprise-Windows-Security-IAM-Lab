# 03 - Role-Based Access Control (RBAC)

[← 02 - Active Directory](02-ActiveDirectory.md) · Next: [04 - Least Privilege →](04-LeastPrivilege.md)

The one rule I stuck to: **folders give permissions to groups, and users get access by being in a group.** No user's name ever appears on a folder's permission list.

```mermaid
flowchart LR
    subgraph Users
        P["priya.sharma"]
        R["rohit.verma"]
    end
    subgraph Groups
        HRR["HR_Read"]
        ITA["IT_Admin"]
    end
    subgraph Shares["Shares on DC01"]
        HRS["HR"]
        FIN["Finance"]
        SAL["Sales"]
        ITS["IT"]
    end
    P --> HRR
    R --> ITA
    HRR -- Read --> HRS
    ITA -- Full --> HRS
    ITA -- Full --> FIN
    ITA -- Full --> SAL
    ITA -- Full --> ITS
```

Why bother? If Priya moves from HR to Finance, I take her out of `HR_Read` and put her in `Finance_Read`. That's it. I don't have to remember every folder she ever had access to.

---

## The groups

All nine live in the `Groups` OU and are **Global** security groups (that detail matters later for auditing, see [07](07-Auditing.md)).

| Group | What it grants |
|---|---|
| `HR_Read` | Read-only access to the HR share |
| `HR_Modify` | Read and write access to the HR share |
| `Finance_Read` | Read-only access to the Finance share |
| `Finance_Modify` | Read and write access to the Finance share |
| `Sales_Read` | Read-only access to the Sales share |
| `Sales_Modify` | Read and write access to the Sales share |
| `IT_Admin` | Full control on all shares, plus local admin on CLIENT01 |
| `VPN_Users` | Simulated VPN access (placeholder for a real VPN policy) |
| `Remote_Users` | Remote Desktop access |

The naming is boring on purpose. `HR_Read` tells you exactly what it does without opening it.

![All nine security groups](../Screenshots/Groups/all-security-groups.png)

---

## Permission matrix

| Share | `_Read` group | `_Modify` group | `IT_Admin` |
|---|---|---|---|
| `\\DC01\HR` | Read | Modify | Full control |
| `\\DC01\Finance` | Read | Modify | Full control |
| `\\DC01\Sales` | Read | Modify | Full control |
| `\\DC01\IT` | n/a | n/a | Full control |

For each share I:

1. **Removed the default permissions** that let broad groups in (this turned out to matter, see [04](04-LeastPrivilege.md)).
2. Gave the department's `_Read` group **Read**.
3. Gave the department's `_Modify` group **Modify**.
4. Gave `IT_Admin` **Full control**.

I also added `IT_Admin` to the local **Administrators** group on CLIENT01, so IT can manage the workstation without using the domain admin account.

<p align="center">
  <img src="../Screenshots/Groups/hr-read-members.png" width="48%" alt="HR_Read group members">
  <img src="../Screenshots/Groups/it-admin-members.png" width="48%" alt="IT_Admin group members">
</p>

---

## Takeaway

Splitting each department into `_Read` and `_Modify` felt like overkill at first. Then I realized most people only need to *look* at files, and only a few need to change them. Having both groups made least privilege easy to apply instead of something I'd have to bolt on later.
