# Aama Care: website strategy and audit

## Prioritised changes
### High (before public launch)
1. Connect aamacare.com (main) and redirect aamacare.com.np to it. Verify in Google Search Console, submit sitemap.
2. Create the 18 branch emails and test the WhatsApp form on a real phone.
3. Define the replacement guarantee in writing (period, conditions) and publish it on Pricing and the Promise page. It is now advertised but undefined.
4. Add real photos (see photo list) and the first 3 to 5 real testimonials (with written consent) in `src/data/proof.ts`.
5. Native-speaker review of all Nepali text. Lawyer review of Privacy and Terms.
6. Confirm the vetting steps on /vetting-and-training/ match what you actually do (in-person ID check, practical assessment, references).
### Medium (first 60 days)
7. Add the team page (`team` in proof.ts) with real names, roles and photos.
8. Add real numbers to `liveNumbers` (carers trained, families served) only when true.
9. Short video: a trainer, a classroom, a carer's day (with consent).
10. Google Business Profile for the Kathmandu office and each branch; Facebook and Instagram pages linked in `site.ts`.
11. Publish one practical guide per week (plan below).
### Low
12. Nepali translations of guides and the country pages.
13. Case studies, press page, downloadable employer pack.

## Done in this round
Trust stat bar (real facts only), audience triage on the homepage, ethical-model section, testimonials component (hidden until real entries exist), Vetting and training page, audience-based FAQ, expanded How it works, Pricing (model comparison, quote drivers), employer process, nearest-branch box on area pages, vetting block on service pages, richer schema.

## URL map
- / and /ne/
- /services/, /services/{nanny, elderly-care, newborn-care, housekeeper, live-in-care, part-time-help}/
- /areas/, /areas/{12 neighbourhoods}/
- /care-for-parents-in-nepal/ and /ne/care-for-parents/
- /hire-from-nepal/, /hire-from-nepal/{country}/
- /academy/, /academy/{5 courses}/, /academy/branches/{18}/ and Nepali /ne/academy/...
- /vetting-and-training/, /how-it-works/, /pricing/, /promise/, /about/, /faq/, /contact/, /work-with-us/
- /blog/ (25 guides now)
- Planned: /team/, /stories/ (real testimonials), /for-employers/ pack, /locations/{more cities}/ only where actually served.

## Blog: 6-month pillar and cluster plan
Publish only real, useful content. One pillar plus 4 to 6 cluster posts each, linking to each other and to the matching service page.
1. **Hiring a nanny in Nepal** (pillar). Cluster: costs and contract terms (only with confirmed figures), trial day, nanny vs daycare, safety checks, newborn carer.
2. **Elderly care at home** (pillar). Cluster: dementia, falls, medication reminders, hospital visits, choosing a carer, caring for parents from abroad.
3. **Managed payroll and household employment in Nepal**. Cluster: contracts, leave, what to include, direct hire vs agency.
4. **Hiring Nepali caregivers abroad**. One guide per country with sources and last-checked dates (Japan, Türkiye, Malta, Cyprus, Croatia, Germany, Poland, Romania).
5. **Ethical recruitment**. Cluster: scams, worker rights, why workers should not pay, how to verify an agency.
6. **Caregiver careers and training**. Cluster: courses, interview prep, first job, working abroad.
Months 1 to 2: pillars 1 and 2. Months 3 to 4: pillars 3 and 5. Months 5 to 6: pillars 4 and 6, plus Nepali versions of the best performers.

## SEO
- Titles: lead with the service and place, brand last (e.g. "Elderly carer in Kathmandu | Aama Care"). Keep under about 60 characters; descriptions 140 to 160.
- Internal links: every guide links to its service page; every service page links to vetting, pricing and areas; area pages link to the nearest branch.
- Schema in use: EmploymentAgency, FAQPage, Service, Course, EducationalOrganization (branches), Article, WebSite. Add `sameAs` social links and review markup only when real.
- Content gaps: real testimonials, team, per-country employer guides with practical steps, a defined replacement policy, video.
- Do not create city x service pages unless that exact service is truly offered and has unique content.

## Domain, mobile, forms, WhatsApp
- Domain: aamacare.com main, .com.np redirect. Use hello@ or info@ on the same domain.
- Mobile: most Nepali visitors use phones. Keep the floating WhatsApp button, tap targets large, pages light; compress photos to WebP under 200 KB.
- Forms: keep the request form short (need, area, hours). Add a thank-you message and a reply-time promise (e.g. "within one working day") once you can keep it.
- WhatsApp: use a business account with a greeting, away message, quick replies and a catalogue of services. One person owns replies.
- Trust badges: only real ones (company registration number, PAN/VAT, department licence number when you have it). Show them in the footer and on /about/.

## Photos and video to collect (consent required)
Branch fronts with signboards, classrooms with students practising, trainers, certificate days, a team photo, hands-only care shots, a 60 to 90 second brand video, and a 30 second clip from each academy.
