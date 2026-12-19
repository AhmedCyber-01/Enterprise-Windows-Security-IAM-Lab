# 06 - Group Policy

[← 05 - User Lifecycle](05-UserProvisioning.md) · Next: [07 - Windows Auditing →](07-Auditing.md)

I used the **Group Policy Management Console (GPMC)** on DC01 to set password rules, account lockout, and audit policy for the whole domain.

```mermaid
flowchart LR
    G["GPO on DC01"] --> P["Password policy"]
    G --> L["Account lockout"]
    G --> A["Audit policy"]
    P & L --> AC["Every domain account"]
    A --> LOG["What gets written<br/>to the Security log"]
```

---

## Password policy

| Setting | Value |
|---|---|
| Minimum password length | 12 characters |
| Password complexity | Enabled |
| Maximum password age | 90 days |
| Password history | Last 10 passwords remembered |

`IT_Admin` members get a stricter **16-character** minimum through a Fine-Grained Password Policy (see [02](02-ActiveDirectory.md#password-policy)).

---

## Account lockout

| Setting | Value |
|---|---|
| Lockout threshold | 5 failed attempts |
| Lockout duration | 15 minutes |
| Reset failed-attempt counter after | 15 minutes |

This slows down password guessing. After 5 wrong passwords the account is locked for 15 minutes, and the DC logs Event **4740** so it can be picked up in monitoring.

---

## Audit policy

Without audit policy, Windows doesn't record most of the events I care about. I enabled these under **Advanced Audit Policy Configuration**, for both **Success** and **Failure**:

| Audit category | What it captures |
|---|---|
| Logon events | Successful and failed logons |
| User Account Management | Accounts created, deleted, enabled, disabled, password resets |
| Security Group Management | Users added to or removed from groups |
| Object Access | Access to the shared folders |

![Audit User Account Management set to Success and Failure](../Screenshots/GPO/audit-user-account-management.png)

For **Object Access** I also had to configure auditing (a SACL) on each shared folder. The GPO alone only switches the category on. The folder itself has to say *what* to audit.

---

## The problem: no events showed up

After setting the audit policy, I created a test user and checked Event Viewer. Nothing.

The policy was configured but hadn't been applied yet. Group Policy refreshes on a timer, and I was testing before it ran. Forcing a refresh fixed it right away:

```powershell
gpupdate /force
```

After that, the events started appearing.

---

## Takeaway

Saving a GPO and having it actually applied are two different things. Now my habit is: change policy, run `gpupdate /force` (or wait for the refresh), *then* test.
