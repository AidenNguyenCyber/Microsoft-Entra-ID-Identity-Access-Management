# Identity and Access Technical Reference

[Return to the project walkthrough](../README.md)

This reference preserves the supporting SC-300 work behind the main project: directory administration, external collaboration, hybrid identity, recovery, application permissions, governance, and monitoring. The [main walkthrough](../README.md) covers the six central workflows and their screenshots.

The account names and resource values below belong to the training environments. The Microsoft 365 tenant and the Azure resource labs used different directories and permissions. For another run, check the connected tenant, available license, and resource scope before reusing a configuration.

## Contents

1. [Directory administration](#1-directory-administration)
2. [External identities](#2-external-identities)
3. [Hybrid identity](#3-hybrid-identity)
4. [Password recovery and protection](#4-password-recovery-and-protection)
5. [Risk policies and MFA registration](#5-risk-policies-and-mfa-registration)
6. [Defender for Cloud Apps](#6-defender-for-cloud-apps)
7. [Applications, permissions, and consent](#7-applications-permissions-and-consent)
8. [Access governance](#8-access-governance)
9. [Monitoring and improvement](#9-monitoring-and-improvement)
10. [Questions for later review](#10-questions-for-later-review)

## 1. Directory administration

### Users, roles, and recovery

Lab 01 used Chris Green to examine the relationship between an account and administrative authority. Creating the user establishes an identity. Assigning **Application Administrator** adds the permissions associated with that directory role. Removing the role leaves the account in place while removing that source of administrative authority.

The comparison follows a useful sequence: create the user, inspect the available application management actions, assign the role, start a fresh session, and compare the available actions again. A separate InPrivate session avoids confusing the administrator's existing session with the test user's permissions. If the generated initial password was not saved, reset it from an authorized account; recreating the user is unnecessary.

Two views answer different administrative questions:

| View | What it shows |
| --- | --- |
| Users → user → Assigned roles | The authority assigned to one person |
| Roles & admins → role → Assignments | The people assigned to one role |
| PIM assignment views | Whether privilege is eligible or active, and its duration |

**Conditional Access Administrator** does not have general authority to assign directory roles. That operation needs appropriate role management permissions, such as those held by **Privileged Role Administrator**. **Application Administrator** also does not grant Azure subscription ownership. Check the [built-in role permissions](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/permissions-reference) for the actual operation being delegated.

The same lab covered bulk creation, Microsoft Graph, individual licensing, and user deletion and restoration. For CSV provisioning, download the template for that specific operation, preserve its structure, replace the sample domain with the correct tenant domain, validate, submit, and inspect the results for each row. Upload validation and successful account creation are separate checkpoints. A deleted user can normally be restored during the 30-day soft-delete period. See [bulk user creation](https://learn.microsoft.com/en-us/entra/identity/users/users-bulk-add) and [restoring deleted users](https://learn.microsoft.com/en-us/entra/fundamentals/users-restore).

### PowerShell and Microsoft Graph

PowerShell 7 installs alongside Windows PowerShell 5.1. Opening the older shortcut still starts 5.1. Start PowerShell 7, or run `pwsh`, and inspect the process and its available modules:

```powershell
$PSVersionTable.PSVersion
Get-Module -ListAvailable Microsoft.Graph*
Get-MgContext | Select-Object Account, TenantId, Scopes
```

`Get-InstalledModule` reports package installation metadata. `Get-Module -ListAvailable` shows what the current PowerShell process can discover. If they disagree, compare versions and module paths before reinstalling the SDK. The [Graph PowerShell installation guide](https://learn.microsoft.com/en-us/powershell/microsoftgraph/installation) provides the supported setup procedure.

The user creation exercise used delegated `User.ReadWrite.All` permission. A user profile combines display information with a unique user principal name, a valid tenant domain, account state, and a password profile. `UsageLocation` affects license assignment. Department and job title can later support group rules and reporting.

Before a write operation, check `Get-MgContext` for the intended account and tenant. This is especially useful when moving between the Microsoft 365 tenant and a separate Azure lab. [New-MgUser](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.users/new-mguser) documents the supported parameters and permission requirements.

### Tenant properties and privacy information

Lab 02 changed the display name to **Contoso Marketing**, set a technical contact, recorded the tenant ID, and added organizational privacy information.

| Item | Purpose |
| --- | --- |
| Tenant display name | Organization name shown in interfaces |
| Tenant ID | Directory identifier used by authentication and administration tools |
| Tenant domain | Sign-in namespace, such as the lab's `onmicrosoft.com` domain |
| User principal name | An individual user's sign-in identifier |
| Privacy contact and statement URL | Information made available to employees and guests |

Changing the display name does not rename the domain or create a different tenant. The `onmicrosoft.com` flow redirected to the Microsoft 365 admin center. Microsoft manages that namespace; DNS ownership verification applies when adding a purchased custom domain. The exercise did not complete a purchased-domain setup. See [managing an onmicrosoft.com domain](https://learn.microsoft.com/en-us/microsoft-365/admin/setup/add-or-replace-your-onmicrosoftcom-domain) and [adding a custom domain](https://learn.microsoft.com/en-us/entra/fundamentals/add-custom-domain).

The privacy configuration used **Allan Deyoung** as the contact and linked a sample organizational statement. The user-facing check was **My Account → Settings & Privacy → Privacy**. This verifies that the configured statement is accessible to the people expected to read it. See [organizational properties and privacy information](https://learn.microsoft.com/en-us/entra/fundamentals/properties-area).

### Group membership and licensing

Lab 03 used three group patterns:

| Group | Configuration | Purpose |
| --- | --- | --- |
| `sg-SC300-O365` | Security group with assigned membership; Delia Dennis | Assign Office 365 E3 through membership |
| `Northwest Sales` | Microsoft 365 group; Alex Wilber and Bianca Pisani | Collaboration membership |
| `SC300-myDynamicGroup` | Security group with dynamic user membership | Evaluate membership from directory attributes |

The license assignment was made through **Microsoft 365 admin center → Billing → Licenses**, then checked from the group and user views. The group holds the license assignment, and its members inherit the license after processing. Ownership alone does not make a person a member or assign a license to the owner.

If an application remains unavailable, inspect the user's license state, assignment errors, license availability, and usage location. Nested group membership is not expanded recursively for this process. [Group-based licensing](https://learn.microsoft.com/en-us/entra/fundamentals/concept-group-based-licensing) explains the assignment behavior.

The dynamic membership expressions used in the exercise were:

```text
user.objectId -ne null
(user.objectId -ne null) -and (user.userType -eq "Guest")
(user.objectId -ne null) -and (user.userType -eq "Member")
```

The first expression includes both member and guest users; the others separate those populations. These are Entra membership rules, so use `null`, preserve property spelling, and combine expressions with `-and`. Processing is asynchronous: inspect the processing status and resulting membership before relying on a rule. Earlier endpoint work already covered dynamic groups; this exercise connected membership to licensing. See [dynamic membership rules](https://learn.microsoft.com/en-us/entra/identity/users/groups-dynamic-membership).

## 2. External identities

### Collaboration settings and invitations

Labs 04 and 05 covered tenant collaboration settings and individual, CSV, and Graph invitation workflows.

| Setting | Question it answers |
| --- | --- |
| Guest directory access | How much directory information can a guest read? |
| Guest invitation permissions | Who may invite an external person? |
| Collaboration domain restrictions | Which external domains may be invited? |
| Email one-time passcode | How can an eligible guest authenticate without another supported identity? |
| Self-service sign-up | Can configured application user flows onboard guests? |

The lab selected the most restrictive guest directory visibility, allowed members and specified administrative roles to invite, enabled email OTP, and enabled self-service sign-up through user flows. The sign-up switch permits that capability; an application still needs a configured flow. Restricting directory visibility also does not remove a guest's separately assigned application or file access. See [external collaboration settings](https://learn.microsoft.com/en-us/entra/external-id/external-collaboration-settings-configure).

Invitation, redemption, and authorization occur at different points. Creating an invitation can create a Guest object before the recipient accepts it. Redemption establishes the external identity's relationship with the tenant. Access to a resource still depends on the applicable assignment and policy.

For bulk invitations, use the invitation template and preserve its headers and version row when present. The bulk user creation template serves a different operation. Enter individual addresses and the intended redirect URL, validate the file, submit the job, and review failures. Dummy addresses can demonstrate formatting but cannot establish delivery or redemption. [Bulk B2B invitations](https://learn.microsoft.com/en-us/entra/external-id/tutorial-bulk-invite) covers the CSV process.

For Graph invitations, `User.Invite.All` is narrower than the lab's broader `User.ReadWrite.All`. The signed-in account must also be allowed to invite guests. `New-MgInvitation` creates the invitation; `SendInvitationMessage` determines whether Graph sends the email and defaults to false. An invitation object by itself does not establish that mail was delivered. See the [invitation API](https://learn.microsoft.com/en-us/graph/api/invitation-post?view=graph-rest-1.0) and [New-MgInvitation](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.identity.signins/new-mginvitation).

### Google federation

Lab 06 examined Google federation for invited Gmail users. Google authenticates the user, while Entra maintains the guest representation and applies the resource tenant's access controls.

The setup sequence was to create a Google project, configure its consent screen, create a Web application OAuth client, register the required Microsoft redirect URIs, add a test user while the app remained in testing, and enter the credentials under **External Identities → All identity providers → Google**. The tenant-specific redirect URIs must match the tenant ID or domain and the registered values exactly.

The client ID identifies the integration; the client secret authenticates it. The practical validation is invitation redemption, redirection to Google, and access to the intended tenant resource. Microsoft's [Google federation guide](https://learn.microsoft.com/en-us/entra/external-id/google-federation) documents this Gmail flow and distinguishes it from federation for Google Workspace domains.

## 3. Hybrid identity

Lab 07 connected the directory concepts to on-premises AD DS. The workflow prepared AD DS, aligned user UPN suffixes with a verified cloud domain, installed Entra Connect Sync, selected pass-through authentication and Seamless SSO, limited synchronization to the intended OUs and users, and reviewed hybrid device join.

| Component | Function |
| --- | --- |
| Connect Sync | Synchronizes selected directory objects and attributes |
| Pass-through authentication | Uses an on-premises agent to validate password sign-ins against AD DS |
| Seamless SSO | Reduces password prompts in supported corporate-device scenarios |
| Hybrid join | Gives an AD DS domain-joined device an Entra device identity |

An explicit synchronization scope keeps unintended objects out of the cloud directory. After changing objects in scope, a delta cycle can be requested from the Connect server with its ADSync module available:

```powershell
Start-ADSyncSyncCycle -PolicyType Delta
```

On the Windows device, inspect its registration state:

```text
dsregcmd /status
```

For hybrid join, check both `DomainJoined` and `AzureAdJoined`, and compare the device ID with its directory record. A synchronized user does not establish that the authentication agent is healthy. A directory device record also does not establish Intune enrollment or compliance.

Modern Entra-joined and hybrid-joined Windows devices commonly use a Primary Refresh Token for SSO. Keep that mechanism distinct from the feature specifically named **Seamless SSO**. References: [pass-through authentication](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-pta), [Seamless SSO](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sso), and [interpreting device registration status](https://learn.microsoft.com/en-us/entra/identity/devices/troubleshoot-device-dsregcmd).

## 4. Password recovery and protection

### Self-service password reset

Lab 09 scoped password reset to **SSPRTesters**, containing Alex Wilber, Allan Deyoung, and Bianca Pisani. Grady Archie, outside the pilot group, provided the scope comparison.

The full reset workflow has four checkpoints:

1. The user belongs to the enabled population.
2. The user has enough registered recovery methods permitted by policy.
3. Verification succeeds during the reset flow.
4. The new password works at sign-in.

Administrative accounts can have different reset requirements, so compare the intended ordinary test users when checking the group boundary. Combined security-information registration can support both MFA and SSPR, but the operations differ: MFA verifies identity during authentication; SSPR verifies identity before resetting a password. Registering Authenticator or a phone number completes enrollment for that method, not the entire reset test.

References: [SSPR behavior](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-sspr-howitworks) and [combined registration](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-registration-mfa-sspr-combined).

### Smart lockout and password protection

Lab 12 changed the lockout duration to **120 seconds** under **Authentication methods → Password protection**. The threshold affects the initial lockout decision; duration governs the lockout interval. Smart lockout considers repeated bad-password behavior, so submitting the same wrong password a fixed number of times is not a universal test of its threshold. See [smart lockout behavior](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-password-smart-lockout).

The page also contains **Audit** and **Enforced** settings for on-premises Entra Password Protection. Those modes control how an on-premises protection deployment handles rejected passwords. They are separate from cloud smart lockout and from AD DS account-lockout policy. Check the component actually handling the authentication or password change before interpreting an outcome. [On-premises protection modes](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-password-ban-bad-on-premises-operations) explains that deployment's behavior.

## 5. Risk policies and MFA registration

### User risk and sign-in risk

Lab 14 examined two distinct signals. **User risk** estimates whether an identity is compromised. **Sign-in risk** evaluates an individual authentication attempt.

| Policy | Scope and condition | Grant control |
| --- | --- | --- |
| `User Risk Remediation` | All users except MOD Administrator; all resources; high user risk | Require risk remediation |
| `Sign-in Risk Policy` | Same user and resource scope; high sign-in risk | Require multifactor authentication |

The administrator exclusion preserved management access in the exercise. A broader rollout needs its own emergency-access arrangements and validation of the intended population. Risk conditions belong in separate policies so the user-risk and sign-in-risk decisions can be evaluated independently.

**Require risk remediation** adapts the response to the threat and authentication method. Password users can be required to complete MFA and a secure password change; passwordless users can have sessions revoked and be required to authenticate again. Selecting this control also adds an authentication-strength requirement and **Sign-in frequency → Every time**. Current prerequisites include Entra ID P2 or the relevant Entra Suite entitlement. See [risk policy configuration](https://learn.microsoft.com/en-us/entra/id-protection/howto-identity-protection-configure-risk-policies) and [risk policy behavior](https://learn.microsoft.com/en-us/entra/id-protection/concept-identity-protection-policies).

A saved or enabled policy does not establish that an account was risky or remediated. For an actual event, correlate the detection, risk level, affected user, and Conditional Access result. The configuration describes the response; the sign-in and risk records establish what happened.

### MFA registration policy

Lab 15 addressed readiness to satisfy later authentication requirements. The ID Protection registration policy targets users who need to enroll methods. Its configuration includes the assigned population, exclusions, enabled state, and the user registration experience.

Registration does not itself require MFA for every application or sign-in. Microsoft documents a registration period for this policy, while other tenant policies can require registration sooner. Interpret the prompt alongside the full authentication policy configuration. See [ID Protection MFA registration](https://learn.microsoft.com/en-us/entra/id-protection/howto-identity-protection-configure-mfa-policy).

## 6. Defender for Cloud Apps

### Discovery and app governance

Lab 17 used **Dropbox** to examine the app catalog and sanctioned or unsanctioned tags. The training portal placed the relevant discovery and catalog pages under newer **SaaS apps** labels. Searching for Dropbox directly resolved the navigation difference when the expected Cloud storage category was absent.

An unsanctioned tag records an organization's decision about an app. Blocking depends on an enforcement integration. With the appropriate Defender for Endpoint integration and network protection, app domains can be distributed to managed endpoints for blocking. The tag alone does not establish that an unmanaged browser is blocked, and synchronization can take longer than the short delay in a lab guide.

References: [governing discovered apps](https://learn.microsoft.com/en-us/defender-cloud-apps/governance-discovery) and [endpoint enforcement integration](https://learn.microsoft.com/en-us/defender-cloud-apps/mde-govern).

### Access and session controls

Lab 18 used the Conditional Access policy **Monitor Pradeep using Forms**, targeting Pradeep Gupta and Microsoft Forms with **Use Conditional Access App Control → Monitor only**. This routes the applicable session through the monitoring control. A monitoring notice does not establish that a download restriction was configured.

The Defender access policy **Monitor Microsoft Forms access** used the Forms application, the exercise's device filter, a **Test** action, and an alert destination. Its review path was the activity log filtered to Forms. The relevant record should identify the user, app, time, and matching policy.

Three settings determine the behavior: Entra selects sessions for App Control; Defender's access or session policy evaluates supported activity; the policy action determines monitoring, alerting, or enforcement. A policy configured with Test remains a test policy. If an application is unavailable during setup, also inspect service initialization and application onboarding. See [Conditional Access App Control](https://learn.microsoft.com/en-us/defender-cloud-apps/proxy-intro-aad).

## 7. Applications, permissions, and consent

### Registration and exposed API

Lab 19 registered **Demo app**. Its Web platform used `https://localhost` as a training redirect URI. The client credential was named **SC300 lab secret** with a three-month lifetime. A redirect URI defines an allowed authentication response destination; it does not deploy an application there.

The application/client ID identifies the registration, and the tenant ID identifies the directory. A client secret authenticates a confidential client. Its secret value is different from its secret ID and is available to copy when created.

The shorter `api://DemoAppAPI` identifier was rejected. The tenant accepted the default `api://<application-client-id>` form, which became the prefix for these exposed scopes:

| Scope | Consent setting | Intended operation |
| --- | --- | --- |
| `Employees.Read.All` | Admins and users | Read employee records |
| `Employees.Write.All` | Admins only | Change employee records |

Both scopes are delegated permissions. Requiring administrator consent for the write scope does not turn it into an application permission. Application permissions support access without a signed-in user. The `.All` text in a scope name also does not implement authorization: the API must validate the token, check permissions, and enforce access to its records.

Defining scopes lets clients request those permissions. It does not create an employee database or implement the API endpoints. References: [exposing a web API](https://learn.microsoft.com/en-us/entra/identity-platform/quickstart-configure-app-expose-web-apis) and [delegated and application permissions](https://learn.microsoft.com/en-us/entra/identity-platform/permissions-consent-overview).

### Custom directory role

The role named **My custom app role** contained these directory permissions:

```text
microsoft.directory/servicePrincipals/managePasswordSingleSignOnCredentials
microsoft.directory/servicePrincipals/synchronizationCredentials/manage
```

Despite its name, this is an Entra directory role for managing specified enterprise-application credentials. It is separate from an app role exposed to an application's consumers. These two permissions do not grant every application administration action or user assignment. Microsoft lists assignment management separately as `microsoft.directory/servicePrincipals/appRoleAssignedTo/update`. See [enterprise application permissions for custom roles](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/custom-enterprise-app-permissions).

### Enterprise application assignment

Lab 20 added **GitHub Enterprise Cloud – Enterprise Account** from the gallery and selected Adele Vance and MOD Administrator for assignment. The enterprise application is the application's service-principal representation in the tenant.

Assignments determine who may use an application where assignment is required and can carry an application role. Adding the gallery object and assigning users does not complete SAML configuration or provisioning. For restricted access, inspect **Assignment required?**, the application's supported behavior, and its own authorization settings. See [assigning users and groups](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/assign-user-or-group-access-portal).

### Tenant-wide admin consent

Lab 21 examined **App registrations → Demo app → API permissions** and **Enterprise applications → Demo app → Permissions**. Both require checking what the application requests and whether the administrator can approve it.

Consent defines what an application may do. Assignment identifies who may use it. Assigning a user does not approve every requested API permission, and tenant-wide consent does not bypass an assignment-required policy. Review the resource API and whether each permission is delegated or application access before granting consent.

The consent warning concerns earlier tenant-wide grants for that application. It does not mean that approving Demo app revokes permissions for every application in the directory. Microsoft's [admin consent guidance](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/grant-admin-consent) explains the approval and replacement behavior.

## 8. Access governance

### Catalogs and access packages

Lab 22 used the **Marketing** catalog to organize departmental resources. The guide listed Retail, Box, Salesforce, and a Brand SharePoint site as examples, allowing available tenant resources as substitutes. Adele Vance was the additional catalog owner. External users were not enabled for this catalog.

| Object | Responsibility |
| --- | --- |
| Catalog | Contains resources and delegates their management |
| Resource | A group, enterprise application, or SharePoint site that can be offered |
| Access package | Bundles resource roles into a requestable access offering |
| Assignment policy | Defines eligibility, approval, and lifecycle requirements |
| Assignment | Grants one user access under the policy |

A catalog can be staged disabled and enabled when ready. Adding resources to it does not grant all marketing users access. Adding a catalog owner delegates management responsibility rather than membership in every contained resource. See [catalog creation and management](https://learn.microsoft.com/en-us/entra/id-governance/entitlement-management-catalog-create).

Lab 22 also configured guest reviews across Microsoft 365 groups: guest-only scope, group owners as reviewers, three-day duration, automatic application of results, and removal when reviewers did not respond. This differs from the annual internal **Sales and Marketing** review in the main walkthrough. The captured reviews were **Not started**; their creation did not yet establish completed decisions or revoked access. A no-response removal rule makes reviewer availability and the deadline consequential.

### Terms of use: reference for Lab 23

Lab 23 was set aside. This section preserves the workflow for a future run rather than recording a completed acceptance test.

The exercise specifies an English PDF titled **Contoso Terms of Use**, an internal name of **Testing terms of use**, required expansion of the document, and per-device consent off. The **Enforce ToU** Conditional Access policy targets Adele Vance and all resources, requiring acceptance through a grant control.

Uploading the PDF makes the document available. The Conditional Access policy determines when acceptance is required. Validation should include acceptance or decline, the resulting access decision, acceptance reporting, and audit history. Users can revisit organizational notices through their account privacy settings.

Consent renewal can follow a common calendar schedule or a duration measured from each user's acceptance. Updating the PDF can require reacceptance. Per-device consent introduces device-registration considerations. See [terms of use configuration and reporting](https://learn.microsoft.com/en-us/entra/identity/conditional-access/terms-of-use).

### External-user lifecycle: reference for Lab 24

Lab 24 was also set aside. Its reference workflow covers blocking and removing governed external guests after their last access-package assignment ends, including a configurable removal delay and zero days for immediate removal.

This lifecycle applies to guests invited through entitlement management and guests explicitly brought under its governance. It is not a general deletion policy for every Guest object. Existing invited guests may remain ungoverned unless their lifecycle is changed.

For a governed guest, the final access-package assignment can trigger cleanup even if separate resource assignments remain. Blocking also prevents that guest from returning to request another package. The intended relationship matters: a departed contractor and a recurring partner may need different lifecycle settings. References: [external-user lifecycle settings](https://learn.microsoft.com/en-us/entra/id-governance/entitlement-management-external-users) and [governed and ungoverned guests](https://learn.microsoft.com/en-us/entra/id-governance/entitlement-management-access-package-manage-lifecycle).

## 9. Monitoring and improvement

### Microsoft Sentinel and KQL

Lab 27 connected identity administration to security monitoring. Log Analytics provides the workspace and tables; Sentinel provides security analysis; the Entra connector and diagnostic settings deliver selected identity logs.

`SigninLogs` contains interactive sign-in records, while `AuditLogs` records directory activity such as user, group, and application changes. Installing the Entra solution in Content hub is one setup step. Connector permissions, diagnostic settings, selected log categories, and actual ingestion must also be in place.

The Cloud Slice restricted connector configuration, so this exercise stopped short of a verified log ingestion and query result. For another run, first check that the expected table contains recent records. A missing table, ingestion delay, time range, or filter can explain an empty query. An empty result alone does not establish that no suspicious activity occurred. See the [Entra connector and supported tables](https://learn.microsoft.com/en-us/azure/sentinel/connect-azure-active-directory).

### Identity Secure Score

Lab 28 selected the user-risk recommendation and drafted **User risk protection policy** for medium and high user risk, excluding the lab administrator. The configuration used risk remediation and a phishing-resistant authentication strength in **Report-only** mode.

Report-only evaluates the policy without enforcing its access decision. This work therefore records a proposed control and its evaluation configuration, not completed enforcement or a measured reduction in account compromise.

The review process is to understand the recommendation, identify the affected users, configure the intended control, validate its effect, and review the recommendation after processing. The score updates periodically and may lag configuration changes. A useful operational record describes the control and resulting behavior alongside the score. See [Identity Secure Score](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-identity-secure-score).

## 10. Questions for later review

Use these questions to reproduce the reasoning behind the configurations:

1. Why can successful authentication still end in denied application access?
2. How do an Entra directory role, Azure resource role, application role, and group membership differ?
3. Which parts of licensing follow group membership, and where would you inspect an assignment error?
4. What separates an invitation, redemption, and resource authorization?
5. How do MFA registration, an MFA requirement, and SSPR support different operations?
6. What additional components are needed for an unsanctioned app tag to cause endpoint blocking?
7. Why does a delegated scope remain delegated when only administrators can consent to it?
8. What application work remains after defining API scopes?
9. Why does placing resources in a catalog not grant access by itself?
10. Which guests are affected when their final access-package assignment ends?
11. How does a saved policy differ from a simulated result or an actual access decision?
12. What would you inspect before interpreting an empty sign-in query?
13. Why can an application open without a fresh MFA prompt, and which sign-in details would establish the actual reason?
14. What does `whoami` establish about a Windows session, and why does Azure Contributor alone not grant an administrator login inside the VM?
15. Why must the metadata request run on the intended VM, and why does its token need the Key Vault audience?
16. Which identity reads the secret: the person connected through RDP or the VM's managed identity?
17. What remains after creating an access review before membership changes take effect?
18. How do the eligibility period, activation maximum, and requested activation duration differ?

For each answer, identify the principal, the resource, the permission or policy, the test performed, and the resulting state.
