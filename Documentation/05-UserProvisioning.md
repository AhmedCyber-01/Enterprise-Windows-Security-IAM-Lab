# 05 - User Lifecycle (Joiner, Mover, Leaver)

[← 04 - Least Privilege](04-LeastPrivilege.md) · Next: [06 - Group Policy →](06-GroupPolicy.md)

Accounts don't just get created and forgotten. People join, change teams, and leave, and their access has to keep up each time. I walked through all three stages by hand first, then scripted them.

```mermaid
flowchart LR
    J["<b>Joiner</b><br/>create account<br/>add to group"] --> M["<b>Mover</b><br/>swap groups<br/>move OU"]
    M --> L["<b>Leaver</b><br/>remove groups<br/>disable, move"]
    J --> L
```

---

## Joiner: onboarding a new user

1. Create the account in the right department OU.
2. Set a temporary password and tick **User must change password at next logon**.
3. Add the user to their department group (`_Read` or `_Modify`).
4. Log in as them on CLIENT01 and confirm they can open their share.

Script: [`ProvisionUser.ps1`](../PowerShell/ProvisionUser.ps1). Example:

```powershell
.\ProvisionUser.ps1 -FirstName Arjun -LastName Mehta -Department Finance -AccessLevel Read
```

---

## Mover: changing departments

1. Remove the user from their old department group.
2. Add them to the new department group.
3. Move the account to the new department's OU.
4. Log in as them and check: old share **denied**, new share **allowed**.

The check in step 4 matters. Forgetting step 1 is the classic way people pile up access from every team they've ever been on.

---

## Leaver: offboarding

```mermaid
flowchart TB
    A["Remove from every<br/>security group"] --> B["Disable the account"]
    B --> C["Move to<br/>Disabled Users OU"]
    C --> D["Keep it for the retention<br/>period, then delete"]
```

1. **Remove the user from all security groups.**
2. Disable the account.
3. Move it to the `Disabled Users` OU.

I keep the account instead of deleting it right away, so its history is still there if someone needs to look into what it did.

Script: [`DisableUser.ps1`](../PowerShell/DisableUser.ps1)

```powershell
.\DisableUser.ps1 -Username priya.sharma
```

---

## The mistake I made

My first version of the offboarding script only **disabled** the account and moved it. It didn't touch group memberships.

That looks fine until you think about what happens if the account gets re-enabled, by accident or by someone who shouldn't. It comes back with all its old access, instantly.

```mermaid
flowchart TB
    subgraph V1["❌ My first version"]
        direction LR
        A1["Disable"] --> B1["Move OU"] --> C1["Re-enabled later?<br/>Full old access"]
    end
    subgraph V2["✅ Fixed version"]
        direction LR
        A2["Remove groups"] --> B2["Disable"] --> C2["Move OU"] --> D2["Re-enabled later?<br/>No access"]
    end
    V1 ~~~ V2
```

I changed the script so it **removes group memberships first**, then disables, then moves. Now even if a disabled account comes back, it has nothing.

---

## Takeaway

Doing each step by hand before scripting it meant I knew exactly what the script needed to do. Making the offboarding mistake myself taught me more than reading about it would have: the *order* of steps matters, not just whether you did them all.
