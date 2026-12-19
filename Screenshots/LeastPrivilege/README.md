# Least Privilege Screenshots

[← All screenshots](../README.md)

Access tests run on CLIENT01 (Windows 11), logged in as each user.

| Image | What it shows |
|---|---|
| [`hr-user-hr-granted.png`](hr-user-hr-granted.png) | `priya.sharma` (HR) can list `\\DC01\HR` |
| [`hr-user-finance-denied.png`](hr-user-finance-denied.png) | `priya.sharma` gets "Access is denied" on `\\DC01\Finance` |
| [`it-admin-all-shares.png`](it-admin-all-shares.png) | `rohit.verma` (IT_Admin) can list HR, Finance, Sales and IT |
