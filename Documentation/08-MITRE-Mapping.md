# 08 - MITRE ATT&CK Mapping

[← 07 - Windows Auditing](07-Auditing.md) · [Back to README](../README.md)

After building the lab, I wanted to look at it from the attacker's side. What would someone actually try against a domain like this, and does anything I built stop it or at least leave a trace?

[MITRE ATT&CK](https://attack.mitre.org/) is a public catalog of real attacker techniques, so I used it to map the lab. To be clear about scope: **I didn't write detection rules for these.** This page maps the controls I configured and the events I verified in [07](07-Auditing.md) to the techniques they relate to.

---

## The big picture

```mermaid
flowchart LR
    subgraph ATK["What an attacker tries"]
        A1["Guess passwords<br/>T1110"]
        A2["Log in with stolen<br/>account T1078.002"]
        A3["Create a backdoor<br/>account T1136.002"]
        A4["Add self to admin<br/>group T1098.007"]
        A5["Browse other teams'<br/>shares T1039"]
    end
    subgraph LAB["What my lab does about it"]
        D1["Lockout after 5 tries<br/>Event 4625 / 4740"]
        D2["Least privilege limits<br/>what the account can reach<br/>Event 4624"]
        D3["Event 4720"]
        D4["Event 4728 / 4732 / 4756"]
        D5["RBAC + no Authenticated<br/>Users on shares"]
    end
    A1 --> D1
    A2 --> D2
    A3 --> D3
    A4 --> D4
    A5 --> D5
```

---

## Technique mapping

| Tactic | Technique | How it would look in this lab | What I built that relates to it | Evidence |
|---|---|---|---|---|
| Credential Access | [T1110.001](https://attack.mitre.org/techniques/T1110/001/) Brute Force: Password Guessing | Trying lots of passwords against one account | Lockout after 5 failed attempts, 12-char complex passwords | Events **4625**, **4740** |
| Credential Access | [T1110.003](https://attack.mitre.org/techniques/T1110/003/) Brute Force: Password Spraying | One common password tried across many accounts | Complexity + length rules make common passwords fail | Many **4625** across different accounts |
| Initial Access / Persistence | [T1078.002](https://attack.mitre.org/techniques/T1078/002/) Valid Accounts: Domain Accounts | Logging in with a stolen `corp.local` account | Least privilege: a stolen HR account can only reach the HR share | Event **4624** |
| Persistence | [T1136.002](https://attack.mitre.org/techniques/T1136/002/) Create Account: Domain Account | Creating a new domain user as a backdoor | User Account Management auditing | Event **4720** |
| Persistence / Privilege Escalation | [T1098.007](https://attack.mitre.org/techniques/T1098/007/) Account Manipulation: Additional Local or Domain Groups | Adding a compromised account to `IT_Admin` or Domain Admins | Security Group Management auditing, stricter password policy for `IT_Admin` | Events **4728 / 4732 / 4756** |
| Persistence | [T1098](https://attack.mitre.org/techniques/T1098/) Account Manipulation | Re-enabling an old account or resetting its password | Offboarding strips groups first, so a re-enabled account has no access | Events **4722**, **4724** |
| Discovery | [T1135](https://attack.mitre.org/techniques/T1135/) Network Share Discovery | Listing shares on DC01 to see what's there | Removed `Authenticated Users`, so shares aren't open to everyone | Object Access auditing on shares |
| Collection | [T1039](https://attack.mitre.org/techniques/T1039/) Data from Network Shared Drive | Copying files from Finance or HR shares | Separate `_Read` / `_Modify` groups per department | "Access is denied" in my [04](04-LeastPrivilege.md) tests |
| Defense Evasion / Privilege Escalation | [T1484.001](https://attack.mitre.org/techniques/T1484/001/) Domain Policy Modification: Group Policy Modification | Changing a GPO to weaken password or audit policy | Only domain admins can edit GPOs | *Not audited in this lab yet* |

---

## Mitigations I actually applied

ATT&CK also lists mitigations. These are the ones my lab really implements:

| Mitigation | Where it shows up in my lab |
|---|---|
| [M1027](https://attack.mitre.org/mitigations/M1027/) Password Policies | 12-char minimum, complexity, history of 10, 90-day max age ([06](06-GroupPolicy.md)) |
| [M1036](https://attack.mitre.org/mitigations/M1036/) Account Use Policies | Lockout after 5 failed attempts for 15 minutes ([06](06-GroupPolicy.md)) |
| [M1026](https://attack.mitre.org/mitigations/M1026/) Privileged Account Management | 16-char fine-grained policy for `IT_Admin`, IT uses `IT_Admin` instead of Domain Admin ([02](02-ActiveDirectory.md), [03](03-RBAC.md)) |
| [M1018](https://attack.mitre.org/mitigations/M1018/) User Account Management | Joiner/mover/leaver process, offboarding removes all groups ([05](05-UserProvisioning.md)) |
| [M1022](https://attack.mitre.org/mitigations/M1022/) Restrict File and Directory Permissions | Group-based share permissions, `Authenticated Users` removed ([03](03-RBAC.md), [04](04-LeastPrivilege.md)) |

---

## Gaps I can see

Doing this mapping made it obvious what the lab *doesn't* cover yet:

- **No central log collection.** The events exist, but only on DC01. In a real company, nobody would catch a 4728 at 2am by opening Event Viewer. Logs need to go to a SIEM with alerts.
- **GPO changes aren't audited.** Someone with admin rights could weaken my password policy (T1484.001) and I'd have no record of it. Turning on Directory Service Changes auditing would fix that.
- **No process-level visibility.** If a stolen account runs `net group "Domain Admins" /domain` to look around (T1069.002, Permission Groups Discovery), the Security log won't show it. Sysmon or command-line process auditing would.
- **No MFA.** Lockout slows password guessing down, but a correct stolen password still works (T1078). MFA is the real fix, and it's outside what this lab covers.

---

## Takeaway

Mapping the lab to ATT&CK changed how I see what I built. Before, it was "I set up AD and groups." Now I can say *which* attacker behaviors each setting gets in the way of, and just as importantly, which ones would get through. The gaps list is basically my plan for the next version of this lab.
