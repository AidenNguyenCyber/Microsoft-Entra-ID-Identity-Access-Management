<p align="center">
  <img src="assets/entra-identity-access-banner.png" alt="Snowy owl mascot beside an identity credential, with Microsoft Entra ID and Identity & Access Management titles" width="1000">
</p>

# Microsoft Entra ID: Identity & Access Management

V1 | 2026-12-17

## Background

Employees need access to business applications, administrators need permission to maintain them, and workloads need credentials to reach other services. Those needs change over time. An account that can sign in should still face the right application restrictions, and an administrator should be able to request additional authority for a task without holding it continuously.

This project follows those access decisions through the Contoso Marketing training environment and separate Azure resource labs. I configured targeted authentication and application policies, signed in to a Windows VM with an Entra account, retrieved a Key Vault secret through a VM's managed identity, and configured access reviews and privileged role activation. The work covers both the configuration and the resulting user or workload experience.

The six workflows below form the main project. The [technical reference](docs/technical-reference.md) preserves the surrounding directory, guest access, hybrid identity, application permissions, and governance material for later use. Each environment retains its own accounts and resource names; these were separate lab deployments rather than one shared production tenant.

## Project overview

| Area | Configuration | Recorded result |
| --- | --- | --- |
| Stronger authentication | Conditional Access MFA requirement for Delia Dennis and Office 365 | Policy enabled; Office opened without a new MFA prompt during the test |
| Application restrictions | Sway blocking policy for DebraB | Baseline access confirmed, then access denied after enabling the policy |
| Windows VM access | Entra login, an Azure VM login role, and the lab's RDP settings | `whoami` returned the Entra identity inside Windows |
| Workload access | VM managed identity with a Key Vault access policy | Retrieved `SC300-TestSecret` from inside the VM |
| Continuing access | Annual review of Sales and Marketing membership | Review created with Alex Wilber as reviewer; captured before it started |
| Administrative privilege | Eligible Compliance Administrator access with activation requirements | Role settings configured and Miriam Graham's activation request submitted |

## Navigation

1. [Require MFA for an application](#1-require-mfa-for-an-application)
2. [Restrict application access](#2-restrict-application-access)
3. [Sign in to a Windows VM with Entra ID](#3-sign-in-to-a-windows-vm-with-entra-id)
4. [Retrieve a secret with a managed identity](#4-retrieve-a-secret-with-a-managed-identity)
5. [Review continuing access](#5-review-continuing-access)
6. [Control privileged role activation](#6-control-privileged-role-activation)

| Reference | Contents |
| --- | --- |
| [Technical reference](docs/technical-reference.md) | Supporting configurations, commands, troubleshooting, and review questions |
| [Screenshot index](docs/screenshots.md) | Nine walkthrough figures and four additional captures |
| [Managed identity script](scripts/Get-ManagedIdentityKeyVaultSecret.ps1) | Parameterized Key Vault retrieval that returns metadata without displaying the secret |

## Environment and permissions

The Microsoft 365 exercises used an E5 training tenant. The VM and Key Vault exercises used separate Azure lab environments with their own subscriptions, directories, and preassigned permissions. Switching environments required checking the active account and tenant before configuring a policy or assigning access.

| Component | Lab value |
| --- | --- |
| Organization display name | Contoso Marketing |
| Microsoft 365 domain | `lodsm493199.onmicrosoft.com` |
| Administration | Entra admin center, Microsoft 365 admin center, Azure portal, Microsoft Defender portal |
| Windows VM sign-in | `elvm68373139` in `rgEL` |
| VM sign-in account | `User2-68373139@LODSPRODMSLEARNMCA.onmicrosoft.com` |
| Managed identity resources | `vmKeyVault`, `keyVault68396066`, `rgSC300KeyVault` |
| Test secret | `SC300-TestSecret` |
| Azure resource role comparison | Existing assignment at `msEntraRG` |

Several controls appear together in the portals but govern different operations:

| Control | What it governs | Example |
| --- | --- | --- |
| Entra directory role | Directory and supported Microsoft service administration | Compliance Administrator |
| Azure RBAC role | Access at an Azure management group, subscription, resource group, or resource | Virtual Machine Administrator Login |
| Key Vault data permissions | Operations on secrets, keys, or certificates | The VM identity's secret access policy |
| Enterprise application assignment | Users or groups assigned to an application | Adele Vance assigned to the GitHub gallery application |
| Conditional Access | Conditions and controls for access to a target resource | Require MFA or block Sway |

An administrator's ability to configure a VM, a user's ability to sign in to Windows, and a workload's ability to read a vault secret require separate authorization. The [Azure and Entra role comparison](https://learn.microsoft.com/en-us/azure/role-based-access-control/rbac-and-directory-admin-roles) explains the platform boundaries. The earlier [Microsoft 365 Endpoint Management project](https://github.com/AidenNguyenCyber/Microsoft-365-Endpoint-Management) covers device enrollment, compliance, and Intune administration; this project extends the identity and access work.

## 1. Require MFA for an application

### Scope and configuration

Lab 08 used Delia Dennis's Office 365 access to examine a targeted MFA requirement. Keeping the assignment to one user and one resource made it possible to inspect the policy and test its behavior without affecting the rest of the tenant.

| Setting | Configuration |
| --- | --- |
| Policy name | `MFA_for_Delia` |
| Included user | Delia Dennis |
| Target resource | Office 365 |
| Grant control | Require multifactor authentication |
| State | On |

In the Entra admin center, I opened **Conditional Access**, created the policy, selected Delia under **Users**, and chose Office 365 under **Target resources**. Under **Grant**, I selected **Grant access** and **Require multifactor authentication**, then enabled the policy. Delia's earlier license assignment supplied the application access needed for the test.

![Enabled MFA policy for Delia Dennis](assets/screenshots/lab08-mfa-policy.webp)

The saved summary shows one user, one resource, and the MFA requirement. It also shows **Network: Not configured** and **Locations: All trusted locations**. The exercise called for any network/location, so the captured scope needs to be checked when reproducing the policy. The screenshot does not establish an MFA requirement covering every location.

### Sign-in result

Office opened during the test without a fresh MFA prompt. That observation alone does not explain whether this policy applied or how authentication was satisfied. Entra can accept an existing MFA claim, but the sign-in record would be needed to establish the reason for this particular event.

For a repeat test, locate Delia's event in **Sign-in logs** using the application and time. Inspect **Conditional Access** for the evaluated policies, then **Authentication Details** for the method and MFA result. Check the resource, location, and client conditions against the event as well. Microsoft's [MFA reporting guidance](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-mfa-reporting) describes how previously satisfied claims affect interpretation.

The separate per-user MFA page uses **Enabled**, **Enforced**, and **Disabled** states. A user protected by Conditional Access can still appear Disabled there. Method registration, an MFA requirement, and a new challenge are different parts of the process. The [per-user MFA documentation](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-mfa-userstates) explains those states.

The resulting policy gives the administrator a defined user and application scope to evaluate. The operational check is the sign-in decision and authentication record, rather than the presence of a prompt on its own.

## 2. Restrict application access

### Baseline and blocking test

Lab 13 used Microsoft Sway to test an application restriction. I first opened Sway as DebraB to establish that the account had access. The Microsoft 365 landing page redirected to Copilot, so I went directly to [Sway](https://sway.cloud.microsoft) to test the intended resource.

I then created the following Conditional Access policy:

| Setting | Value |
| --- | --- |
| Policy name | `Block Sway for DebraB` |
| User | DebraB |
| Resource | Sway |
| Grant control | Block access |
| State during the test | On |
| State after the exercise | Off |

After enabling the policy, I used a fresh InPrivate sign-in. DebraB authenticated successfully, then received the resource access-denied message.

![DebraB denied access during the Sway test](assets/screenshots/lab13-sway-access-denied.webp)

The denial demonstrates the distinction between establishing an identity and authorizing that identity to use an application. The account's successful sign-in did not bypass the resource restriction.

![Sway blocking policy turned off after testing](assets/screenshots/lab13-block-policy.webp)

The policy was turned off after the test. Its captured Off state records the cleanup step; it does not describe the state used to produce the denial. The [supporting baseline capture](assets/screenshots/lab13-sway-baseline.webp) preserves the accessible Sway page from before the block.

### What If and session controls

The same exercise used **What If** with DebraB, Sway, Windows, and Browser. This tool evaluates the supplied scenario against enabled and report-only policies. It does not perform a real sign-in or test every application dependency. Because the Sway policy had already been turned off, its later evaluation should not be expected to reproduce the earlier enabled test. See [Conditional Access What If](https://learn.microsoft.com/en-us/entra/identity/conditional-access/what-if-tool).

A second policy configured **Sign-in frequency** for Grady Archie and Office 365 at **30 days**, with the state set to **Report-only**. It was configured for evaluation, so it did not enforce that interval. When enforced, sign-in frequency controls reauthentication; it is not an exact timer that closes every application window. Microsoft's [report-only guidance](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-report-only) and [session controls](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-session-lifetime) describe the distinction.

### Troubleshooting

| Observation | Check |
| --- | --- |
| Office opens Copilot | Navigate directly to the application selected in the policy |
| Sway still opens after the policy change | Confirm the test account, close the previous InPrivate session, and start a new sign-in |
| What If lists the policy as not applicable | Inspect policy state, user and resource assignments, and the simulated conditions |
| A saved policy produces no restriction | Check whether it is Off or Report-only, then inspect the actual sign-in event |

This workflow established a working access baseline, changed one control, and repeated the sign-in. It produced a clear application denial while retaining the account's ability to authenticate.

## 3. Sign in to a Windows VM with Entra ID

### VM and login authorization

Lab 10 moved Windows VM access from the local administrator used for setup to an Entra identity. The VM's login integration and an Azure login role were both required for the cloud account to enter the guest operating system.

| Layer | Configuration |
| --- | --- |
| VM | `elvm68373139`, Windows 11 Enterprise |
| Resource group | `rgEL` |
| Identity integration | Login with Microsoft Entra ID enabled; system-assigned identity enabled |
| Login role | Virtual Machine Administrator Login for User2, inherited from the resource group |
| Network access | RDP permitted by the lab NSG from the selected source IP |
| Initial local administrator | `vmEntraAdmin` |
| Entra sign-in | `AzureAD\User2-68373139@LODSPRODMSLEARNMCA.onmicrosoft.com` |

The login role was already assigned in the environment. I verified the inherited assignment instead of creating a duplicate. Azure Owner or Contributor access to manage the VM does not automatically grant a guest OS login role. Microsoft documents the [VM login roles and prerequisites](https://learn.microsoft.com/en-us/entra/identity/devices/howto-vm-sign-in-azure-ad-windows).

### Connection procedure

1. Create the Windows VM with Entra login enabled and inspect the inherited login role.
2. Download the RDP file and connect with the local administrator to prepare Windows.
3. Follow the exercise's connection method by clearing the option that requires Network Level Authentication in Remote Desktop settings.
4. Copy the connection file as `elvm68373139-EntraID.rdp` and add the two properties below on separate lines.
5. Open the modified connection and enter the Entra account at the Windows sign-in screen.
6. Run `whoami` inside the session to verify the account actually in use.

```text
enablecredsspsupport:i:0
authentication level:i:2
```

![RDP properties used for the Entra sign-in lab](assets/screenshots/lab10-rdp-configuration.webp)

The file retains the local username from the original connection. The identity inside the completed Windows session is shown by the command output:

```text
C:\Users\User2-68373139>whoami
azuread\user2-68373139
```

![whoami confirms the Entra user inside the Windows VM](assets/screenshots/lab10-entra-whoami.webp)

### RDP settings and troubleshooting

`enablecredsspsupport:i:0` disables CredSSP for the connection. `authentication level:i:2` controls the warning when server authentication fails; it does not enable MFA. These properties and the NLA change belong to the method used in this exercise. Their meanings are defined in the [RDP property reference](https://learn.microsoft.com/en-us/azure/virtual-desktop/rdp-properties).

For a new deployment, Microsoft's supported **Use a web account to sign in to the remote computer** option provides another Entra sign-in path, using `enablerdsaadauth:i:1`. That path requires a resolvable hostname matching the Entra device and does not support an IP address in place of the hostname. Its client and host prerequisites should be checked before choosing the connection method.

The portal's image-selection path differed from the instructions. I used **Virtual machines → Create → Image → See all images** to locate the Windows image. A resource-policy deployment error also required inspecting the policy details rather than assuming that the VM size was the cause.

The initial connection problem was resolved by allowing TCP 3389 from the selected source IP in the lab NSG. This fixed network reachability. The inherited role authorized guest access, and the Entra account supplied the Windows identity. Checking those layers separately prevented a network failure from being mistaken for an identity problem.

The completed session used the Entra account, as shown by `whoami`. That gives administrators a way to manage VM login through centrally assigned identities and roles while keeping initial local setup separate from normal user access.

## 4. Retrieve a secret with a managed identity

### Resource setup and permissions

Lab 16 connected a Windows VM to Key Vault through its system-assigned managed identity. I created the vault, enabled the VM identity, granted that principal secret permissions, and retrieved the test secret from inside the VM. The workload obtained its access token from Azure without storing a separate application password in the script.

| Setting | Value |
| --- | --- |
| Resource group | `rgSC300KeyVault` |
| VM | `vmKeyVault` |
| Identity | System assigned |
| Vault | `keyVault68396066` |
| Permission model | Vault access policy |
| Secret | `SC300-TestSecret` |
| Permission template | Secret Management |

Enabling the managed identity creates the workload principal. The vault access policy then authorizes that principal to perform specific operations. When more than one principal appeared under the same display name, I matched the VM's **Identity → System assigned → Object (principal) ID** to the identity selected for the policy.

![Secret permissions selected for the vmKeyVault principal](assets/screenshots/lab16-key-vault-access-policy.webp)

The selected template included **Get, List, Set, Delete, Recover, Backup, and Restore** for secrets. The visible key and certificate permissions were not selected. The [saved access-policy list](assets/screenshots/lab16-saved-access-policies.webp) also records the VM principal alongside the lab user.

Those secret-management permissions are broader than this retrieval task requires. Reading a known secret requires Get; List supports discovery. A later deployment could narrow the assignment to the workload's actual operations. Microsoft recommends Azure RBAC for new vaults, where **Key Vault Secrets User** is the relevant read-secret role. This lab used the access-policy model, as captured above. See [access policies](https://learn.microsoft.com/en-us/azure/key-vault/general/assign-access-policy) and the [Key Vault RBAC guide](https://learn.microsoft.com/en-us/azure/key-vault/general/rbac-guide).

### Token and retrieval commands

The request runs inside the VM that owns the identity. Azure's Instance Metadata Service at `169.254.169.254` supplies that VM's identity context. Cloud Shell or a PowerShell session on another computer does not use `vmKeyVault`'s identity merely because it uses the same command.

```powershell
$tokenUri = 'http://169.254.169.254/metadata/identity/oauth2/token' +
    '?api-version=2018-02-01&resource=https%3A%2F%2Fvault.azure.net'

$tokenRequest = @{
    Uri         = $tokenUri
    Method      = 'Get'
    Headers     = @{ Metadata = 'true' }
    TimeoutSec  = 20
    ErrorAction = 'Stop'
}
$tokenResponse = Invoke-RestMethod @tokenRequest

$secretUri = 'https://keyVault68396066.vault.azure.net/' +
    'secrets/SC300-TestSecret?api-version=2016-10-01'

$secretRequest = @{
    Uri         = $secretUri
    Method      = 'Get'
    Headers     = @{ Authorization = "Bearer $($tokenResponse.access_token)" }
    TimeoutSec  = 20
    ErrorAction = 'Stop'
}
$secret = Invoke-RestMethod @secretRequest

$secret | Select-Object id,
    @{ Name = 'Retrieved'; Expression = {
        -not [string]::IsNullOrEmpty($_.value)
    } },
    @{ Name = 'Enabled'; Expression = { $_.attributes.enabled } }
```

The API versions are retained from the original workflow and Microsoft's [Windows VM managed identity tutorial](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/tutorial-windows-managed-identities-vm-access). The selected output contains the secret identifier, a retrieval indicator, and its enabled state. The token and value remain out of the displayed output.

The reusable [PowerShell script](scripts/Get-ManagedIdentityKeyVaultSecret.ps1) accepts the vault and secret names, checks the responses, and reports the same type of metadata:

```powershell
.\scripts\Get-ManagedIdentityKeyVaultSecret.ps1 -VaultName 'keyVault68396066' -SecretName 'SC300-TestSecret'
```

### Result and troubleshooting

The secret retrieval completed from inside `vmKeyVault` using its managed identity. The retained screenshots document the permission configuration; the final retrieval was completed without a separate screenshot.

| Stage | What to check when it fails |
| --- | --- |
| VM connection | Resolve RDP or Bastion reachability before investigating the token request |
| Identity | Confirm system-assigned identity is enabled on the VM where the command runs |
| Token | Use the metadata endpoint and request the Key Vault audience, `https://vault.azure.net` |
| Authorization | Match the VM principal ID to the policy and confirm the vault's permission model |
| Resource access | Check vault network restrictions, the secret name, and the secret's state |
| Response | Inspect the returned identifier and attributes without printing credentials |

A token from the metadata service establishes the identity used for the request. Key Vault still evaluates permission to read the secret. This design removes a separately managed sign-in credential from the workload while retaining explicit authorization at the vault.

## 5. Review continuing access

### Review ownership and schedule

Group membership can remain in place after an employee changes responsibilities. Lab 25 addressed that problem by assigning a named reviewer to reassess Sales and Marketing membership on a recurring schedule.

| Setting | Configuration |
| --- | --- |
| Review name | `SC300 Access Review Test` |
| Review type | Teams + Groups |
| Resource | Sales and Marketing |
| User scope | All users |
| Reviewer | Alex Wilber |
| Recurrence | Annually |
| Duration and remaining settings | Exercise defaults retained |

I opened **ID Governance → Access reviews → New access review**, selected the group, chose the reviewer, configured recurrence, reviewed the settings, and created the review.

![Created access reviews with Not started status](assets/screenshots/lab25-access-review.webp)

The new review appears alongside the guest review created in the governance exercises. Both were **Not started** at capture time. The work here establishes the review's scope, ownership, and schedule; it does not record completed reviewer decisions or removed membership.

### Applying review decisions

A review needs to move through decisions, completion, and application of results before it changes access. Results may be applied automatically when configured or applied by an administrator. The final operational check is the resource membership after those decisions take effect. Microsoft's [review creation](https://learn.microsoft.com/en-us/entra/id-governance/create-access-review) and [completion and application guidance](https://learn.microsoft.com/en-us/entra/id-governance/complete-access-review) cover those stages.

The separate guest review from Lab 22 used a different arrangement: guest users across Microsoft 365 groups, group owners as reviewers, a three-day duration, automatic application of results, and removal when reviewers did not respond. Those settings should not be assumed for the annual internal review, which retained its exercise defaults.

For ongoing administration, the reviewer, deadline, no-response behavior, and application setting need to work together. An annual schedule establishes responsibility, but the organization also needs a reviewer who can make the decision and a process that applies it. This complements the sign-in controls by reassessing whether the underlying access should continue.

## 6. Control privileged role activation

### Eligible access and activation requirements

Lab 26 configured Compliance Administrator access for Miriam Graham. The assignment made her eligible to request the role, while the role settings defined the conditions for activation.

| Setting | Configuration |
| --- | --- |
| Role | Compliance Administrator |
| Eligible user | Miriam Graham |
| Maximum activation duration | 8 hours |
| Authentication | Azure MFA, as labeled in the captured portal |
| Business justification | Required |
| Approval | Required |
| Selected approver | MOD Administrator |

In **PIM → Microsoft Entra roles → Settings**, I opened Compliance Administrator and configured the activation requirements. I then created an **Eligible** assignment for Miriam.

![Compliance Administrator activation settings](assets/screenshots/lab26-pim-role-settings.webp)

From Miriam's account, I opened **PIM → My roles → Eligible assignments**, selected Compliance Administrator, and requested activation with a business justification. The exercise specified two hours for the task, within the role's eight-hour maximum.

![Scheduled activation request for Miriam Graham](assets/screenshots/lab26-pim-activation-request.webp)

The final notification records a **scheduled activation request** for Miriam and Compliance Administrator. It does not provide a separate approval result or active-role verification. The completed work is the eligible assignment, activation requirements, and submitted request.

### Duration and approval

| Time setting | Meaning |
| --- | --- |
| Eligibility period | How long the user may request activation |
| Maximum activation duration | The role policy's upper limit for one activation |
| Requested duration | The time requested for the current task |

An approver reviews a request when approval is required. An approved activation creates temporary active access, and deactivation removes that assignment. Application access may reflect a role change after its own refresh or cache behavior, so expiration should not be described as instantly closing every session. See Microsoft's [role activation](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-how-to-activate-role) and [role settings](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-how-to-change-default-settings) documentation.

The configured workflow gives the administrator a reason, duration, and approval decision to associate with additional authority. Eligibility alone does not make the role continuously active.

### Azure resource roles

Lab 11 provided a useful comparison through PIM for Azure resources. The Cloud Slice environment already contained an active, permanent **API Management Service Contributor** assignment for `User1-68394559` at the lab resource scope. I inspected that assignment; it was not a temporary activation created by this project.

| Attribute | Azure resource example | Entra role example |
| --- | --- | --- |
| Permission system | Azure RBAC | Entra directory roles |
| Role | API Management Service Contributor | Compliance Administrator |
| Scope | Azure resource hierarchy | Directory and supported services |
| Recorded work | Inspected existing active, permanent assignment | Configured eligibility and activation requirements; submitted request |

The [supporting capture](assets/screenshots/lab11-azure-resource-role.webp) shows the existing assignment as Assigned and Permanent. Active describes the assignment's current use; permanent describes its duration. Eligible access permits activation under the configured conditions. Microsoft's [Azure resource PIM assignment guide](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/pim-resource-roles-assign-roles) explains those choices.

## Operational impact

The project covers access at several points in its lifecycle. The Sway test demonstrated that an authenticated user could still be denied a selected application. The Windows session established a working Entra login through an Azure role. The Key Vault workflow allowed a workload to retrieve a secret using its own identity. Access reviews added scheduled ownership checks, and PIM placed conditions around requests for administrative authority.

The troubleshooting followed the same pattern across services: identify the account or principal, confirm the resource and scope, inspect the applicable permission, and test the resulting behavior. That approach was particularly useful when a network connection failed before authentication, a policy remained in Report-only, or a saved configuration represented a different stage from the captured result.

## Further reference

The [technical reference](docs/technical-reference.md) contains the supporting work on directory administration, licensing, external identities, hybrid authentication, password recovery, risk policies, Defender for Cloud Apps, application consent, access packages, and monitoring. It also retains Terms of Use and external-user lifecycle material for later study and records the Sentinel connector restriction encountered in the training environment.

The lab context comes from the [Microsoft Learning SC-300 exercises](https://github.com/MicrosoftLearning/SC-300-Identity-and-Access-Administrator). The configurations, screenshots, and results above record this project; the Microsoft documentation links provide the product reference for a future deployment.
