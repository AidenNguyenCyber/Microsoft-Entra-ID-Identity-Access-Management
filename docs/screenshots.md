# Entra ID lab screenshots and evidence

[Back to the main Entra ID project](../README.md)

The walkthrough uses nine figures. The original captures are retained without changing their contents; filenames identify the lab and the result or setting shown.

## Walkthrough figures

| Figure | Lab | Capture | Visible state |
| --- | --- | --- | --- |
| 1 | 08 | [MFA policy](../assets/screenshots/lab08-mfa-policy.webp) | `MFA_for_Delia` is On with one user, one resource, and an MFA requirement. The summary also displays Network: Not configured and Locations: All trusted locations. |
| 2 | 13 | [Sway access denied](../assets/screenshots/lab13-sway-access-denied.webp) | DebraB authenticated but was denied access to the resource during the blocking test. |
| 3 | 13 | [Sway policy after the test](../assets/screenshots/lab13-block-policy.webp) | The blocking policy is Off after the exercise. |
| 4 | 10 | [RDP connection settings](../assets/screenshots/lab10-rdp-configuration.webp) | The connection file contains the CredSSP and server-authentication properties used in the lab. |
| 5 | 10 | [Windows session identity](../assets/screenshots/lab10-entra-whoami.webp) | `whoami` returns `azuread\user2-68373139`. |
| 6 | 16 | [Key Vault secret permissions](../assets/screenshots/lab16-key-vault-access-policy.webp) | Secret Management permissions selected for the VM identity; visible key and certificate permissions are unselected. |
| 7 | 25 | [Access reviews](../assets/screenshots/lab25-access-review.webp) | Internal and guest reviews have been created and show Not started. |
| 8 | 26 | [PIM role settings](../assets/screenshots/lab26-pim-role-settings.webp) | Eight-hour maximum, MFA, justification, approval, and MOD Administrator selected as approver. |
| 9 | 26 | [PIM activation request](../assets/screenshots/lab26-pim-activation-request.webp) | Scheduled activation request for Miriam Graham and Compliance Administrator. |

## Supporting screenshots

| Lab | Capture | Context |
| --- | --- | --- |
| 08 | [MFA grant control](../assets/screenshots/lab08-mfa-grant-control.webp) | Require multifactor authentication is selected. Require authentication strength is a separate, unselected option. |
| 13 | [Sway baseline](../assets/screenshots/lab13-sway-baseline.webp) | Accessible Sway page before the blocking test. The page does not display the signed-in identity; the denial capture identifies DebraB. |
| 11 | [Azure resource role](../assets/screenshots/lab11-azure-resource-role.webp) | Existing active, permanent role assignment for User1. This is separate from the Entra activation request. |
| 16 | [Saved Key Vault access policies](../assets/screenshots/lab16-saved-access-policies.webp) | The saved list contains the `vmKeyVault` principal and the lab user. |

The Key Vault secret retrieval was completed without a final screenshot. Its workflow and result are documented in the [managed identity section](../README.md#4-retrieve-a-secret-with-a-managed-identity).
