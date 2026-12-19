# 07 - Windows Auditing

[← 06 - Group Policy](06-GroupPolicy.md) · [Back to README](../README.md)

With audit policy in place, I wanted to see exactly what each admin action looks like in the Windows Security log. So for each one I did the action myself and then found the event it created in **Event Viewer** on DC01.

```mermaid
flowchart LR
    A["Do the action<br/>(e.g. create user)"] --> B["Find the event<br/>in Event Viewer"]
    B --> C["Confirm Event ID<br/>and details"]
    C --> D["Forward to Splunk"]
```

---

## Events I verified

| Action I took | Event ID | What it means |
|---|---|---|
| Created a user | **4720** | A user account was created |
| Enabled a user | **4722** | A user account was enabled |
| User changed own password | **4723** | Attempt to change a password |
| Admin reset a password | **4724** | Attempt to reset a password |
| Disabled a user | **4725** | A user account was disabled |
| Deleted a user | **4726** | A user account was deleted |
| Added a user to a group | **4728 / 4732 / 4756** | Depends on group scope (see below) |
| Added a user to Domain Admins | **4728** | Domain Admins is a Global group |
| Logged in successfully | **4624** | Successful logon |
| Typed a wrong password | **4625** | Failed logon |
| Failed 5 times in a row | **4740** | Account locked out |

![Event 4720: a user account was created on DC01](../Screenshots/AD/event-viewer-4720.png)

---

## Group membership: three different Event IDs

This one surprised me. "User added to a group" isn't a single event. Which ID you get depends on the group's **scope**:

```mermaid
flowchart TB
    A["User added to a security group"] --> B{"Group scope?"}
    B -->|Global| C["4728"]
    B -->|Domain Local| D["4732"]
    B -->|Universal| E["4756"]
```

All my RBAC groups are Global, so they produce **4728**. But a detection that only watches 4728 would miss someone being added to a Domain Local group like the built-in `Administrators`, which logs **4732**. If you're monitoring for privilege changes, you need all three.

---

## Events worth alerting on

From doing this, these are the ones I'd watch most closely in a real environment:

- **4728/4732/4756 on privileged groups** (Domain Admins, Administrators): someone just got admin rights
- **Lots of 4625 for one account in a short time**: password guessing
- **4740**: an account got locked out, often the result of the above
- **4720 outside of normal onboarding**: an account nobody asked for

---

## Takeaway

Knowing what an action looks like in the log is what makes detection possible. You can't write a rule for an event you've never seen. Generating each event myself and finding it in Event Viewer turned a list of Event IDs into something I actually understand.
