# Lessons Learned

[← Back to README](README.md)

Each doc page ends with its own takeaway. This page is for the things that showed up across the whole project.

---

## Technical

**DNS comes first.** My very first blocker, the failed domain join, had nothing to do with AD itself. The client was asking my router for DNS instead of the DC. Now when something AD-related breaks, I check DNS before anything else.

**"Enabled" doesn't mean "working."** Auditing taught me this twice. The audit GPO did nothing until `gpupdate /force` applied it. Then Object Access auditing still logged nothing until I set a SACL on the actual folder. Turning a setting on is only one step. Checking that it took effect is the other.

**Group scope changes the Event ID.** Adding a user to a Global, Domain Local, or Universal group logs 4728, 4732, or 4756. A detection that only looks for one of them has a blind spot.

**Least privilege has to be tested as the user.** My RBAC groups were set up right, and a Sales user could *still* see the IT share because of a leftover `Authenticated Users` permission. I only found it by logging in as that user and trying.

**Offboarding is about order, not just steps.** My first offboarding script disabled accounts but left their group memberships alone. If one of those accounts got re-enabled, it would have come straight back with full access. Removing groups *first* closes that gap.

---

## How I worked

- **Manual first, script second.** Doing each task by hand in ADUC before scripting it meant I knew which parameters actually mattered. The scripts came out shorter and more correct because of it.
- **Generate the event before trusting it.** I didn't assume an action would log what the docs said. I did the action, then went and found the event. That's how I learned about the three different group-membership Event IDs.
- **My mistakes were the best material.** The offboarding gap and the leftover share permission taught me more than anything that went right, which is why they're written up in detail.

---

## What I'd do differently

- **Two domain controllers from day one**, so I could learn replication and see what happens when one goes down.
- **Install Sysmon early.** I only thought about process-level logging after finishing the Security log work. It would have given much more detail about what an account actually did after logging in.
- **Keep a mistake log while building.** I wrote these docs afterward, and some smaller problems I hit didn't make it in because I'd forgotten the details. Next time I'm writing things down as they happen.
