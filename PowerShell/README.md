# PowerShell Scripts

[← Back to README](../README.md)

Small scripts that automate the AD tasks from the docs. I did every one of these by hand first, then scripted it once I knew exactly what needed to happen.

All scripts are meant to run **on DC01**, in a PowerShell window opened as a domain admin, with the `ActiveDirectory` module available (it comes with the AD DS role).

| Script | What it does | Related doc |
|---|---|---|
| [`CreateGroups.ps1`](CreateGroups.ps1) | Creates the nine RBAC security groups in the `Groups` OU | [03 - RBAC](../Documentation/03-RBAC.md) |
| [`CreateUsers.ps1`](CreateUsers.ps1) | Bulk-creates users from a CSV into their department OU | [02 - Active Directory](../Documentation/02-ActiveDirectory.md) |
| [`ProvisionUser.ps1`](ProvisionUser.ps1) | Onboards one user and adds them to the right group | [05 - User Lifecycle](../Documentation/05-UserProvisioning.md) |
| [`DisableUser.ps1`](DisableUser.ps1) | Offboards a user: removes groups, disables, moves to `Disabled Users` | [05 - User Lifecycle](../Documentation/05-UserProvisioning.md) |

---

## Order to run them in

```mermaid
flowchart LR
    A["CreateGroups.ps1"] --> B["CreateUsers.ps1"]
    B --> C["ProvisionUser.ps1<br/>(new hires)"]
    C --> D["DisableUser.ps1<br/>(leavers)"]
```

Groups need to exist before anything tries to add users to them.

---

## Usage

**Create the groups**

```powershell
.\CreateGroups.ps1
```

**Bulk-create users.** Copy [`Users.example.csv`](Users.example.csv) to `C:\Lab\Users.csv`, edit it, then:

```powershell
.\CreateUsers.ps1
```

**Onboard one person**

```powershell
.\ProvisionUser.ps1 -FirstName Arjun -LastName Mehta -Department Finance -AccessLevel Read
```

`-Department` must be HR, Finance, IT, or Sales. `-AccessLevel` is Read or Modify. IT users always go into `IT_Admin`.

**Offboard someone**

```powershell
.\DisableUser.ps1 -Username priya.sharma
```

---

## Things to know

- All scripts skip or stop if the user/group already exists, so re-running them won't create duplicates.
- The temporary password `ChangeMe123!` is hardcoded **because this is a lab**. Users must change it at first logon. In a real environment I'd generate a unique random password per user and hand it over securely.
- Real CSVs are git-ignored so actual user lists never get committed. Only the example file is tracked.
