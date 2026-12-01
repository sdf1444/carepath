# CarePath User Guide

CarePath is a portfolio demonstration using synthetic patients and clinical information only. It does not provide medical advice or diagnosis and must not be used with real patient data.

## Sign in

Start the application, open `http://localhost:3000`, and sign in with one of the seeded demo accounts:

| Role | Email | Password |
| --- | --- | --- |
| Clinician | `clinician@example.test` | `password123` |
| Clinical lead | `lead@example.test` | `password123` |
| Admin | `admin@example.test` | `password123` |

Use **Sign out** in the header to end the session.

## Caseload

After signing in, the caseload dashboard shows:

- Assigned patients for clinicians
- All patients for clinical leads and admins
- Caseload totals
- Patients needing attention
- Stage counts
- Each patient's current next action and due date

Open a patient using the patient name or **Open** link.

## Find patients

Open **Patients** in the header.

- Search by patient name or patient reference.
- Filter by care stage.
- Select **Apply filters** to update results.
- Select **Clear** or **Clear filters** to remove search criteria.

Clinical leads and admins can view the patient directory; clinicians only see patients assigned to them.

## Review a patient

The patient page displays:

- Patient identity and assigned clinician
- Current care stage
- Next action and due date
- Care-pathway progress
- Outcome history
- AI case-brief panel
- Care-stage update form
- Immutable pathway audit history

Patient records contain synthetic demonstration data only.

## Update a care pathway

In **Update pathway**:

1. Choose the allowed destination stage.
2. Enter a reason explaining the change.
3. Select **Update pathway**.

The application enforces allowed transitions:

`Referral -> Assessment -> Treatment -> Review -> Treatment or Discharged`

Discharged patients cannot move to another stage. Updates require an assigned-clinician, clinical-lead or admin authorisation. Invalid or unauthorised attempts show an alert and leave the record unchanged.

## Generate an AI case brief

Select **Generate brief** in the **Synthetic case brief** panel.

The result includes:

- Summary
- Confidence
- Observations
- Suggested actions
- Provider/model and prompt-version metadata

The brief is informational and must be checked against the clinical record. It cannot diagnose, prescribe, change care stages or replace clinician judgement.

Generation may show a pending state while the background job runs. Select **Generate brief** again only after the pending state clears.

## Export AI audit metadata

Select **Export audit** on an authorized patient record.

The downloaded CSV contains AI insight identifiers and metadata such as status, kind, prompt version, model, token counts, estimated cost and requester. It does not include generated clinical prose or raw provider prompts.

## Troubleshooting

### The page redirects to sign in

The session expired or ended. Sign in again.

### A patient is unavailable

Clinicians can only open patients assigned to them. Use a clinical lead or admin account to review other patients.

### AI generation remains pending

Confirm that Redis and Sidekiq are running. In Docker, start the worker with `docker compose up worker`.

### AI generation failed

The patient page shows the persisted failure state. Check the application log for the `carepath.ai` event. Do not retry until the provider or configuration issue is resolved.
