-- Initial Help Guides content: Goods-In/Job Sheets (warehouse), the full
-- job lifecycle (manager + engineer), and the Asset Register (finance +
-- manager). help_categories/help_articles have been live since
-- 20260915000000_help_guides.sql but never seeded — same precedent as
-- kb_categories' own seed insert in 20260907020000_knowledge_base.sql.
-- No images/video on any article yet (nothing to capture them from in this
-- environment) — captions/screenshots can be added later from the admin
-- Help Content page without touching this seed data.
with
cat_goods_in as (
  insert into help_categories (name, role, position) values ('Goods-In & Job Sheets', 'warehouse', 1) returning id
),
cat_create_jobs as (
  insert into help_categories (name, role, position) values ('Creating & Scheduling Jobs', 'manager', 2) returning id
),
cat_on_site as (
  insert into help_categories (name, role, position) values ('Working a Job On-Site', 'engineer', 3) returning id
),
cat_review as (
  insert into help_categories (name, role, position) values ('Reviewing & Approving Jobs', 'manager', 4) returning id
),
cat_assets as (
  insert into help_categories (name, role, position) values ('Asset Register', 'finance', 5) returning id
),
cat_assets_admin as (
  insert into help_categories (name, role, position) values ('Asset Register — Admin', 'manager', 6) returning id
)
insert into help_articles (category_id, title, body, position)

-- Goods-In & Job Sheets
select id, 'What a Job Sheet is and picking one to work on', $$A Job Sheet is the record for one prepared kit — everything you scan in, test and configure for a site goes against it. The office creates each Job Sheet; you never create one yourself.

1. Open Goods-In from the kiosk. You'll see every Job Sheet that isn't yet marked Complete, with its reference, customer, site, and current status (Building, Receiving, Configuring, Ready, or Assigned).
2. If the list is empty, there's nothing waiting on stock right now — ask the office to create a Job Sheet from Job Sheets.
3. Tap a Job Sheet to open it. You don't need to wait for it to be in a particular status before working on it — statuses don't lock each other out. If a unit for a job turns up late, after configuration has already started, you can still scan it in.
4. Inside a Job Sheet you'll see four sections in order: Goods-in, Configuration, Software/CMS setup, Closing checklist, and Sign-off. You can come back to any of them at any time before sign-off.$$, 1 from cat_goods_in
union all
select id, 'Scanning and adding stock items', $$This is how you check a physical item onto a Job Sheet as it arrives.

1. Open the Job Sheet and find the Goods-in section at the top.
2. Choose the Manufacturer from the dropdown. If it's not listed, choose "Other…" and type it in.
3. Choose the Model. The list only shows models for the manufacturer you just picked — if yours isn't there, choose "Other…" and type it in. Picking a real catalog model fills in Description for you automatically; you can still edit it.
4. Serial no.: tap the scan button to use the camera, or type it in if there's no barcode. Scanning a label that packs Model/Serial/H-W ID together (common on AV kit) fills in Serial no., H/W ID, and — if it recognises the model — Manufacturer, Model and Description too, all in one go. If it doesn't recognise the model, it still fills in Serial no. and H/W ID, sets Manufacturer to "Other…", and drops the scanned model name into Model for you to tidy up.
5. Fill in H/W ID and Firmware / update if you have them.
6. Tick "Tested — powers on OK" if you've confirmed the unit powers on.
7. Tick "Damaged / DOA" if the unit arrived damaged or dead on arrival, and add a note describing the damage in the box that appears.
8. Tap "Add item". It appears in the table below with the date and time it was received.
9. Made a mistake? Find the row in the table and tap Edit — it reopens the same fields, pre-filled, so you can correct them without losing the item's photo or tested status. You can also add a photo to any row from the table, and delete a row entirely if it was added by mistake.$$, 2 from cat_goods_in
union all
select id, 'Recording test results', $$Every item you scan into Goods-in automatically gets its own row here too — you don't need to add it twice. Only add a row by hand for something that's part of this job but never went through goods-in (e.g. it was already on site).

1. Open the Job Sheet and scroll to the Configuration section.
2. For each item's row, work through the columns:
   - Wi-Fi Dongle: set to Yes, No, or N/A.
   - Tested: tick once the unit's been tested.
   - Licence added: tick once the licence has been applied.
   - TeamViewer added / Philips Wave: tick whichever of these two applies.
   - UXG account: tick once it's been added to the UXG account.
   - Pass: set the overall outcome to Yes, No, or N/A.
3. Type anything worth noting in the Notes box for that row, then tap Save next to it. Every other column saves itself the moment you change it — only Notes needs the Save button.
4. To add an item that never went through Goods-in, type a short description in the box above the table ("Item not from goods-in") and tap "Add item". It'll appear in the table as its own row, ready to fill in the same way.$$, 3 from cat_goods_in
union all
select id, 'Software setup', $$This records what CMS software was installed and any notes about it — it's separate from the per-item Licence/TeamViewer/UXG account checks in Configuration.

1. Open the Job Sheet and find the Software / CMS setup section.
2. Choose the CMS provider from the dropdown. If it's not listed, choose "Other…" and type the name in. If no CMS software applies to this job, choose "N/A".
3. Add any notes in the Notes box.
4. Tap Save.$$, 4 from cat_goods_in
union all
select id, 'The closing checklist and signing off', $$The closing checklist is the last thing to fill in before a Job Sheet can be signed off.

1. Open the Job Sheet and scroll to the Closing checklist section. There are five items: Defects, Missing items, Items packed correctly, Other parts used, Other issues.
2. For each one that applies, tick its checkbox and type what happened in the Detail box next to it.
3. Tap "Add photo" next to any item to attach a photo as evidence (take one with the camera or choose an existing image). Tap Remove to take a photo back off.
4. Tick "Work area left tidy?" once you've checked the area is clean and tidy.
5. Tap Save.
6. When everything above is filled in, scroll down to Sign-off and tap "Sign off & mark Ready". This moves the Job Sheet to Ready status and records who signed it off and when — once it's signed off, that record stays fixed, so make sure the checklist and test results are correct first.$$, 5 from cat_goods_in

-- Creating & Scheduling Jobs
union all
select id, 'Creating a job', $$To create a job, go to Customer Jobs and click New Job.

Fill in:
1. Project — pick the project this job belongs to. If the project has no customer assigned yet, you'll be told to set one on the Projects page first.
2. Site — only sites belonging to that project's customer are offered. If none appear, add a site from the Customers page first.
3. Job sheet (optional) — if a Job Sheet has already been prepared for this site at goods-in, you can link it now.
4. Job type — Installation, Maintenance, Delivery, or Survey.

Click Create job. You'll be taken straight to the new job's own page, where you can assign and schedule it.

Creating an SLA callout instead? Use the SLA section, not New Job — it collects the customer's fixture type and doesn't need a project.$$, 1 from cat_create_jobs
union all
select id, 'Assigning and scheduling an engineer', $$On a job's own page, find the scheduling panel (bottom of the page) and click "Assign / schedule".

Set:
- Assigned to — pick an engineer, or leave as Unassigned.
- Scheduled start / Scheduled end — pick dates. The end date only needs to be later than the start for a multi-day job.
- Provisional — tick this if the date isn't confirmed yet. A provisional job is visible to the engineer but they can't start it (no Start Travelling button) until you untick this once it's confirmed.

Click Save. If the engineer is already booked on something else that overlaps, you'll see a scheduling conflict warning — you can still save over it if that's intentional.

Do this last, after attaching RAMS, a site plan, job information, or equipment — scheduling is what sends the "New Job Scheduled" email to the engineer, so anything attached afterwards won't be included in it.$$, 2 from cat_create_jobs
union all
select id, 'Editing a job and the survey form panel', $$Open the job and use the Edit panel to change its details — customer/site information, job information shown to the engineer, equipment list, and attachments (RAMS, site plan, design pack, parking permit) depending on job type.

For a Survey job, a separate Survey Form panel shows what the engineer has filled in on site once they've started — project, surveyor, site contact details, access notes, and all the technical survey fields (network, cabling, environment, screens). This is read-only from the office side; it's completed by the engineer in the field.$$, 3 from cat_create_jobs
union all
select id, 'Logging an issue against a job', $$On a job's own page, find the issue form and fill in:
1. Severity — Low, Medium, High, or Critical.
2. Description — what's wrong.
3. Blocks completion (tick if applicable) — this automatically creates a linked revisit job, so the follow-up work is tracked as its own job rather than buried in a note.

Click Raise issue.$$, 4 from cat_create_jobs
union all
select id, 'Cancelling, duplicating, or sharing a job', $$Cancel a job — click Cancel job on the job's page, optionally give a reason, and confirm. Only available while the job isn't already cancelled, closed, or a revisit.

Duplicate a job — click Duplicate job to create a fresh copy with the same customer, site, and type, ready to assign and schedule separately. You're taken straight to the new job.

Share a job — use the Share link panel to create a no-login link a customer can open to see the job's status (and, once approved, its photos). Links expire after 30 days and can be revoked at any time from the same panel.$$, 5 from cat_create_jobs

-- Working a Job On-Site
union all
select id, 'Starting travel and checking in', $$When a job is ready to start (scheduled, dispatched, or accepted — not provisional), you'll see a Start Travelling button. Tap it; this needs location access, so make sure location services are enabled.

Once you're on the way, the job shows Check In & Start Work instead. Tapping this records your location against the site (so the office can see how close you actually were) and moves the job into progress.

If location can't be determined, you'll be told to enable location services or check the site has a postcode set, then try again.

A provisional job shows neither button — it isn't confirmed yet, and you'll be able to start once the office changes it to scheduled.$$, 1 from cat_on_site
union all
select id, 'Working a job: pausing, resuming, and tasks', $$Once you're checked in and working, a Pause job button appears. Tap it, enter a reason (required — e.g. waiting on parts, end of shift, site closed), and confirm. The job moves to paused.

To pick it back up, open the job and tap Resume Job.

If the job has a task list, tick each one off as you complete it — all tasks must be checked before you can submit.

Everything you enter — survey/install form fields, tasks, photos — autosaves automatically every 15 seconds, and survives even if you force-close the app, so there's no need to worry about losing work.$$, 2 from cat_on_site
union all
select id, 'Filling in the survey form and completing an installation', $$What you fill in depends on the job type.

Survey jobs show a Survey Form: project, surveyor and site contact details, access & logistics notes, then technical sections covering network, cabling, environment and site conditions, plus one or more screens you can add with their own photos.

Installation, Maintenance, Delivery, and SLA jobs show the job details form instead:
- Job Information and customer contact details at the top, plus any linked documents (RAMS, site plan, design pack, parking permit) and Job Sheet stock items if one's linked — re-scanning serials already captured at goods-in isn't required.
- Parking and site-manager questions.
- Arrival checklist: health & safety, locating the equipment, working order, obvious damage — each Yes/No/N/A, plus arrival photos.
- Player and screen serials (scan with the barcode button, or type them), mount type, power source, network type and signal, then boot test and content-displaying pass/fail checks.
- A completion photo.
- Issues found (if any), with equipment damage status and detail.
- For SLA jobs: the reason for the callout.
- Engineer notes — anything else worth recording.
- Customer sign-off, captured as a signature.$$, 3 from cat_on_site
union all
select id, 'Submitting a job', $$Once everything required is filled in — including tasks ticked off and the customer's signature captured — tap Check Out & Submit.

If anything's missing, you'll see exactly what's still needed under "Can't submit yet" (e.g. remaining tasks, a missing signature, or location not available) rather than a generic error. Fix those and try again.

Submitting needs your location too, same as checking in — it falls back to the site's own location if live GPS isn't available.

Once submitted, the job moves into review, and an office manager approves or rejects it from there.$$, 4 from cat_on_site
union all
select id, 'Working offline', $$Everything you do in the field app works without a signal — check-ins, form entries, photos, signatures — it's all saved to the device first and queued to sync when you're back online.

Tap Outbox to see what's waiting to go up: pending changes and pending media (with their total size), when the last sync attempt was, and anything that's failed and is retrying automatically. Tap Retry now to force a sync attempt immediately.

If device storage is running low, you'll see a warning here — sync soon to free up space, especially before capturing a lot of photos or video.$$, 5 from cat_on_site

-- Reviewing & Approving Jobs
union all
select id, 'Approving a submitted job', $$Submitted jobs appear on the Job Review queue, oldest first. A job with a failed check (boot test, content display, or reported issues) is flagged so you can look at it more carefully before deciding.

Open a job to check it over, then click Approve on its row. This closes the job, generates its completion report, and — if the site has a contact email on file — emails the customer automatically. None of that failing (e.g. report generation) undoes the approval itself; you'll just be told if something didn't go through so you can retry.$$, 1 from cat_review
union all
select id, 'Rejecting a job to Revisit', $$On the Job Review queue, type a reason into the reject field next to the job and click Reject → Revisit (you can't reject without a reason).

This closes the original job as a revisit and automatically creates a new, linked follow-up job for the engineer to complete — the original stays as the record of what happened, and the new job carries the work forward. You can find either from the other via the "Revisit of…" / "Revisit created…" links on the job page.$$, 2 from cat_review

-- Asset Register
union all
select id, 'Adding an asset manually', $$Use this for anything that's part of the estate but never went through goods-in — everything scanned in at the warehouse already gets its own row automatically, so this is only for equipment you're adding by hand (an older install, something bought and fitted outside the usual process, and so on).

1. Go to Asset Register.
2. Click "Add asset manually" at the top of the page.
3. Fill in as much as you know under each section — nothing is required except what you can see directly, so leave anything blank you don't have to hand yet:
   - Identification & device detail: Category, Manufacturer, Model, Serial number, Fixture (e.g. "Reception screen", "Till 3").
   - Location: search for the site by name, store ID, address, town or postcode. If more than one customer has a similarly named site, pick the Customer first to narrow the search.
   - Procurement / financial: Purchase date, Supplier, PO/invoice number, Purchase cost, Depreciation method, Useful life (years), Residual value.
   - Warranty & support: Warranty start/end, Warranty provider, Support contract ref, Support SLA.
   - Lifecycle & status: Status (defaults to Spare), Install date, Expected replacement date, Decommission date, Disposal date, WEEE reference.
4. Because this asset has no linked job, you can type the install date straight in yourself if you know it — this is the one place a manually added asset's install date can come from.
5. Click "Add asset".

The new asset appears at the top of the table straight away. You can come back and fill in anything you left blank later by editing it.$$, 1 from cat_assets
union all
select id, 'Editing an asset''s category, procurement and warranty details', $$1. Find the asset in the table — use the search box to filter by item, serial number, client or site if the list is long.
2. Click "Edit" on its row.
3. Change whatever needs updating. The same sections as when adding an asset are all here: Identification & device detail, Location, Procurement / financial, Warranty & support, and Lifecycle & status.
4. If this asset came from goods-in (it has a linked stock item), its Install date field is locked — it's set automatically when the job it's part of is submitted, and can't be overridden here. You'll see "Set automatically on job submission" under the field as a reminder. For an asset you added manually or imported, the install date is yours to set and change freely.
5. Tick "Needs review" if something about this row still needs checking before it's considered complete — items that come in through goods-in start out flagged this way until their details are filled in.
6. Click "Save".$$, 2 from cat_assets
union all
select id, 'Asset statuses, and what Finance can and can''t do here', $$Every asset has one of five statuses: Spare, In use, Faulty, In repair, or Retired. Set it from the Status dropdown in the asset's Identification & device detail / Lifecycle & status section when adding or editing it.

A quick way to see what still needs attention: tick "Needs review only" above the table to show just the assets flagged that way — typically items that have come in through goods-in but haven't had their financial or warranty details filled in yet.

If you're using the Finance view of the Asset Register (reached from the Finance area rather than Office), you can view, add, and edit assets exactly as described in the other two articles in this section — but two things are different there:
- There's no "Asset Categories" section at the top to add, rename or delete categories. The category list itself is managed by the office team; you pick from whatever's already there.
- There's no "Delete" button on each row. If an asset genuinely needs removing from the register, that has to be done from the Office Asset Register, not from Finance.

Everything else — adding an asset manually, editing its details, searching, and filtering by "Needs review" — works identically in both places.$$, 3 from cat_assets

-- Asset Register — Admin
union all
select id, 'Bulk-importing legacy assets via CSV', $$This is for bringing in a batch of legacy assets that never went through goods-in — not for assets you're adding one at a time (use "Add asset manually" for that) or for the site/job-generation CSV tools above it on the same page.

1. Go to Import (under Admin Tools), and find "3. Import assets from CSV".
2. Prepare your CSV with these columns. Every column is optional except site, which is required unless the asset's status is Spare:
   - category, manufacturer, model, serial_number
   - site, and client (only needed if two sites on file share the same name)
   - install_date (only set this if you actually know it — these assets have no linked job that could ever set it automatically later)
   - purchase_date, supplier, po_or_invoice_number, purchase_cost
   - depreciation_method, useful_life_years, residual_value
   - warranty_start, warranty_end, warranty_provider
   - support_contract_ref, support_sla
   - status (defaults to Spare if left blank)
   - expected_replacement_date, decommission_date, disposal_date, weee_reference
3. A category named in your file that doesn't already exist is created automatically — you don't need to set categories up first.
4. A site that doesn't match an existing one exactly is treated as a row error, not created as a new site — make sure site names in your CSV match what's already on file (check Sites first if you're not sure).
5. Choose your file and click "Import assets".
6. The result message tells you how many rows imported successfully and lists any that failed, with the reason, so you can fix and re-import just those rows if needed.$$, 1 from cat_assets_admin
union all
select id, 'Running the Asset Register report', $$This is the cross-filter overview of everything in the register — use it when you need to answer "what do we have, for this customer / at this site / in this category / in this status" rather than a financial or warranty deep-dive (those are their own reports — see the next article).

1. Go to Report Generator, then Asset Register.
2. Filter by any combination of Customer, Site, Category and Status — leave all of them blank to report on the whole register. Picking a Customer first narrows the Site list to just their sites.
3. Click "Filter" to run it.
4. The report shows: total assets and total purchase cost in scope, a breakdown by status, a breakdown by category, and the full filtered list of assets (item, category, customer, site, status, install date, purchase cost, warranty end).
5. To get the data out, use "Export this view" — PDF, Excel, CSV, or a Zip containing all three. The export always matches exactly whatever filters are currently applied on screen.$$, 2 from cat_assets_admin
union all
select id, 'The Financial, Warranty and Depreciation reports', $$These three live under Asset Register itself (not Report Generator) and each focuses on one specific question, filterable by Category and Status:

Financial report — every procurement detail on file for each asset: supplier, PO/invoice number, cost, depreciation method, useful life, residual value. Totals shown: total purchase cost and total residual value across whatever's in scope.

Warranty report — every asset sorted by whichever warranty expires soonest, with an extra Warranty status filter: Active, Expiring soon (within 90 days), Expired, or No warranty on file. Totals shown: how many are expiring soon, how many have already expired, and how many have no warranty on file at all.

Depreciation report — straight-line depreciation calculated as of today, for every asset that has a purchase date, purchase cost, and useful life on file. Assets missing any of those three still appear in the list (so you can see what's incomplete) but are left out of the totals, since there's nothing to calculate for them. Totals shown: purchase cost, accumulated depreciation, and net book value across the assets that could be calculated. A fully depreciated asset is marked as such next to its book value.

All three are also available from the Finance view of the Asset Register, under the same names.$$, 3 from cat_assets_admin
;
