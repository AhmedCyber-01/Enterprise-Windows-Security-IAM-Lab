# 02 - Active Directory Setup

[← 01 - Environment](01-Environment.md) · Next: [03 - RBAC →](03-RBAC.md)

With the domain running, I set up a structure that looks like a small company: departments, users, groups, and a place for people who've left.

---

## Promoting the domain controller

I installed the **AD DS** role on DC01, promoted it to a domain controller, and created a new forest called `corp.local`. After the reboot I logged in as the domain administrator to make sure the domain was up.

---

## OU structure

I created one OU per department, plus two utility OUs.

```mermaid
flowchart TB
    D["corp.local"]
    D --> HR["HR"]
    D --> FIN["Finance"]
    D --> IT["IT"]
    D --> SAL["Sales"]
    D --> GRP["Groups"]
    D --> DIS["Disabled Users"]
```

| OU | What goes in it |
|---|---|
| HR, Finance, IT, Sales | That department's user accounts |
| Groups | All nine security groups (see [03 - RBAC](03-RBAC.md)) |
| Disabled Users | Accounts of people who've been offboarded |

Why separate OUs per department? Mostly so that if I want a policy for just one team, I can link a GPO to that OU instead of the whole domain.

![OU structure in ADUC](../Screenshots/AD/ou-structure.png)

---

## Users

Every user follows the `firstname.lastname` format, so you can tell who an account belongs to just by looking at it.

| Username | Department | OU |
|---|---|---|
| priya.sharma | HR | HR |
| arjun.mehta | Finance | Finance |
| rohit.verma | IT | IT |
| sneha.rao | Sales | Sales |

I made the first few accounts by hand in **Active Directory Users and Computers (ADUC)** so I'd understand which fields actually matter. After that I wrote [`CreateUsers.ps1`](../PowerShell/CreateUsers.ps1) to bulk-create the rest from a CSV.

<p align="center">
  <img src="../Screenshots/Users/hr-ou.png" width="48%" alt="HR OU containing Priya Sharma">
  <img src="../Screenshots/Users/it-ou.png" width="48%" alt="IT OU">
</p>

More screenshots: [Screenshots/Users](../Screenshots/Users/)

---

## Groups

I created nine security groups, all in the `Groups` OU: `HR_Read`, `HR_Modify`, `Finance_Read`, `Finance_Modify`, `Sales_Read`, `Sales_Modify`, `IT_Admin`, `VPN_Users`, and `Remote_Users`. What each one does and how they're used is in [03 - RBAC](03-RBAC.md).

---

## Password policy

The domain-wide password and lockout rules are set through Group Policy and covered in [06 - Group Policy](06-GroupPolicy.md).

On top of that, I created a **Fine-Grained Password Policy** that applies only to the `IT_Admin` group and requires **16-character** passwords (the rest of the domain needs 12). Admin accounts can do far more damage if they're compromised, so it makes sense for them to have stricter rules than everyone else. Fine-grained policies let you do that without changing the policy for the whole domain.

---

## Takeaway

Thinking about the OU layout before creating any users made everything later easier. Group Policy, permissions, and offboarding all hang off this structure. If I'd dumped everyone into the default `Users` container, I'd have had to redo it.
