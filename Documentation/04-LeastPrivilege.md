# 04 - Least Privilege

[← 03 - RBAC](03-RBAC.md) · Next: [05 - User Lifecycle →](05-UserProvisioning.md)

Setting up permissions is one thing. Checking that they actually do what you think is another. For this step I logged in on CLIENT01 as different users and tried to open things I shouldn't be able to.

---

## How I tested

For each test I signed in to CLIENT01 as the user, opened PowerShell, and ran `dir \\DC01\<share>` (or tried to change or delete a file).

| # | Test | Expected | Result |
|---|---|---|---|
| 1 | HR user (`priya.sharma`) opens HR share | Allowed | ✅ Allowed |
| 2 | HR user opens Finance share | Denied | ✅ Denied |
| 3 | HR_Read user deletes a file in HR share | Denied | ✅ Denied |
| 4 | Finance user modifies a file in HR share | Denied | ✅ Denied |
| 5 | Sales user opens IT share | Denied | ⚠️ **Could see it**, then ✅ Denied after fix |
| 6 | IT_Admin (`rohit.verma`) opens all shares | Full access | ✅ Full access |

<p align="center">
  <img src="../Screenshots/LeastPrivilege/hr-user-hr-granted.png" width="48%" alt="priya.sharma can list the HR share">
  <img src="../Screenshots/LeastPrivilege/hr-user-finance-denied.png" width="48%" alt="priya.sharma gets Access is denied on Finance">
</p>

![rohit.verma can list HR, Finance, Sales and IT](../Screenshots/LeastPrivilege/it-admin-all-shares.png)

---

## The problem I found

Test 5 failed. A Sales user could see the IT share, even though Sales isn't in any group that should give them access.

```mermaid
flowchart LR
    S["Sales user"] --> AU["Authenticated Users<br/>(every logged-in account)"]
    AU -. "leftover default<br/>permission" .-> IT["IT share"]
    S -. "no IT group<br/>membership" .-x IT
```

**Cause:** the IT share still had the default **Authenticated Users** permission. That group includes *every* account that has logged in to the domain, so in practice everyone got in, no matter what my RBAC groups said.

**Fix:** I removed `Authenticated Users` from the share and left only `IT_Admin`. After that, the Sales user got "Access is denied" like they should.

---

## Takeaway

If I'd only looked at the group setup, I would've said the permissions were fine. The groups *were* fine. The problem was a default permission sitting next to them. The only reason I caught it was that I logged in as a low-privilege user and actually tried. Now I treat "test it as the user" as part of the job, not an optional extra.
