export interface Country {
  status?: 'open' | 'government-only' | 'paused' | 'preparing';
  model?: string[];
  slug: string; name: string; flag: string; headline: string; summary: string;
  roles: string[]; payer: string; route: string[]; facts: string[]; watch: string[];
  sources: { label: string; url: string }[];
}

export const countries: Country[] = [
  {
    slug: 'japan', name: 'Japan', flag: 'JP', headline: 'Hire Nepali nursing-care workers for Japan',
    summary: 'Japan accepts foreign nursing-care workers under the Specified Skilled Worker (SSW) system. Nepal joined this system when the two governments signed a Memorandum of Cooperation in 2019.',
    roles: ['Nursing-care worker in care homes and facilities'],
    payer: 'Nepal\'s recruitment policy for Japan follows the employer-pays model: workers should not bear recruitment fees.',
    route: ['The Japanese employer or its partner registers demand', 'Candidates train in Japanese language and care skills in Nepal', 'Candidates pass the Japanese language test and the nursing-care skills test', 'A licensed Nepali foreign-employment agency processes the placement', 'Visa and arrival support, then employer onboarding'],
    facts: ['Candidates must pass a Japanese language test and a professional skills test.', 'Nepal has announced a programme to recruit 20,000 Nepali caregivers for Japan with Japanese and Nepali partners.', 'Only licensed foreign-employment agencies can send workers, and training providers need a dedicated training centre.'],
    watch: ['Rules and test dates change; check the latest with Nepal\'s Department of Foreign Employment.', 'Language level is the biggest factor in who qualifies.'],
    sources: [
      { label: 'Nepal-Japan caregiver programme (Himalayan Times)', url: 'https://thehimalayantimes.com/kathmandu/japan-to-recruit-20000-nepali-caregivers-for-health-sector' },
      { label: 'SSW process for Nepal (Nepal Khabar)', url: 'https://en.nepalkhabar.com/news/detail/8497/' },
    ],
  },
  {
    slug: 'turkiye', name: 'Türkiye', flag: 'TR', headline: 'Hire a Nepali nanny or elderly carer in Türkiye',
    summary: 'Türkiye allows foreigners to work in households only for the care of children, the elderly, disabled and sick people. A Turkish household or agency acts as the sponsoring employer.',
    roles: ['Live-in nanny', 'Elderly carer', 'Care for disabled or sick family members'],
    payer: 'The household employer sponsors the permit and the cost of hiring.',
    route: ['The employer prepares the application, including an e-signature, a fixed-term contract and a notarised undertaking', 'The worker applies at the Turkish mission in the country of residence', 'Processing for Nepal at the mission step takes about 6 to 10 working days', 'The worker travels after the work permit is approved'],
    facts: ['Household work permits are limited to care of children, elderly, disabled and sick people.', 'Nepalis received 7,662 labour permits for Türkiye in the last fiscal year.', 'For childcare, the employer must provide the identity numbers of the children to be cared for.'],
    watch: [
      'In March 2026 Nepal\'s Department of Foreign Employment halted labour permits for 12 West Asian countries, including Israel and Türkiye. Some permits have since resumed, so confirm the current status for this country before any recruitment.',
      'Working without a permit is illegal and brings fines for the employer and risks for the worker.', 'Check current document requirements with a Turkish immigration lawyer.'],
    sources: [
      { label: 'Hiring a foreign nanny in Türkiye (Mondaq)', url: 'https://www.mondaq.com/turkey/work-visas/1664386/hiring-a-foreign-nanny-or-household-worker-in-turkey' },
      { label: 'Work permit evaluation criteria (Ministry of Labour)', url: 'https://www.csgb.gov.tr/uigm/en/calisma-izni/calisma-izni-degerlendirme-kriterleri/' },
      { label: 'Turkish Embassy New Delhi: work visa steps', url: 'https://newdelhi-emb.mfa.gov.tr/Mission/ShowAnnouncement/349369' },
    ],
  },
  {
    slug: 'malta', name: 'Malta', flag: 'MT', headline: 'Hire a Nepali live-in carer in Malta',
    summary: 'Malta issues a Single Permit combining residence and work. Live-in carers have their own application checklist.',
    roles: ['Live-in carer', 'Care worker'],
    payer: 'The employer applies for the permit; our approach is no recruitment fee for workers.',
    route: ['The employer applies through the Single Permit process', 'Live-in carer applications follow their own checklist, including health insurance for the first year', 'Workers complete a pre-departure course before travel'],
    facts: ['Malta now requires a pre-departure course for third-country nationals seeking to work in Malta.', 'The live-in carer checklist requires health insurance covering the first year of the residence permit.'],
    watch: ['Permit rules are updated regularly; confirm with Identità Malta.'],
    sources: [
      { label: 'Live-in carer checklist (Identità)', url: 'https://identita.gov.mt/wp-content/uploads/2026/03/Checklist-New-Application-for-Live-In-Carer.pdf' },
      { label: 'Pre-departure course (Government of Malta)', url: 'https://www.gov.mt/en/Government/DOI/Press%20Releases/Pages/2025/11/27/pr252122en.aspx' },
    ],
  },
  {
    slug: 'cyprus', name: 'Cyprus', flag: 'CY', headline: 'Hiring Nepali care and domestic workers for Cyprus',
    summary: 'Cyprus has become one of the largest European destinations for Nepali workers, with many women working in domestic and care roles.',
    roles: ['Domestic and care worker'],
    payer: 'Practice varies; many workers currently pay for their own placement. We recommend an employer-paid model with no recruitment fee for workers.',
    route: ['The employer or agency applies for the labour permit', 'The worker completes training and document checks in Nepal', 'The worker travels once permits are approved'],
    facts: ['7,314 Nepalis received new labour permits for Cyprus in 11 months of the last fiscal year, including 4,742 women.', 'Most women going to Cyprus work in domestic roles.'],
    watch: ['Nepal restricts migration for domestic work; confirm what is allowed with the Department of Foreign Employment before any recruitment.'],
    sources: [
      { label: 'Nepali workers in Europe (eKantipur)', url: 'https://ekantipur.com/feature/2026/07/16/en/53000-nepali-workers-reached-europe-in-11-months-15-27.html' },
    ],
  },
  {
    slug: 'croatia', name: 'Croatia', flag: 'HR', headline: 'Hiring Nepali care workers for Croatia',
    summary: 'Croatia issues large numbers of stay and work permits to Nepali citizens, mainly in tourism, construction and care.',
    roles: ['Care-home worker'],
    payer: 'Practice varies; we recommend an employer-paid model.',
    route: ['The employer applies for the stay and work permit', 'The worker completes training and checks in Nepal', 'The worker travels once approved'],
    facts: ['Croatia issued over 12,000 permits to Nepali citizens in the first quarter of 2025.', 'Permit numbers for Nepali workers have fallen in 2026 as other nationalities increase.'],
    watch: ['Rules change often, including language requirements for renewals.'],
    sources: [
      { label: 'Croatia work permits for Nepali citizens (Total Croatia News)', url: 'https://total-croatia-news.com/news/croatia-work-permits-nepali-citizens/' },
      { label: 'Foreign workforce shift in Croatia (Croatia Week)', url: 'https://www.croatiaweek.com/croatia-sees-shift-in-foreign-workforce-as-nepalese-numbers-fall-and-filipinos-rise/' },
    ],
  },
  {
    slug: 'israel', name: 'Israel', flag: 'IL', status: 'government-only', headline: 'Caregivers from Nepal to Israel: how the government-to-government route works',
    summary: 'Israel recruits Nepali caregivers through a government-to-government (G2G) agreement, not through private agencies. Employers cannot hire Nepali caregivers directly through an agency in Nepal.',
    roles: ['Caregiver in long-term care facilities', 'Home-based caregiver'],
    payer: 'Costs are set by the G2G process. Israel has said private agencies in Israel are legally entitled to charge workers service fees, while Nepal wants recruitment to stay free or worker-friendly. This is still under discussion.',
    route: ['Israel\'s immigration authority sends a quota and demand letter to Nepal', 'Nepal\'s Department of Foreign Employment publishes a public notice within 40 days', 'Candidates apply and are selected through the government process', 'Visas and travel follow for selected workers'],
    facts: ['The G2G agreement was signed in 2020; Israel had earlier stopped hiring Nepalis through agencies because of irregularities in the hiring process.', 'In 2026 Israel sent a new quota for about 2,300 more caregivers for long-term care facilities.', 'Nepal\'s cabinet approved new protocols covering agriculture and caregiving in January 2026.'],
    watch: [
      'In March 2026 Nepal\'s Department of Foreign Employment halted labour permits for 12 West Asian countries, including Israel and Türkiye. Some permits have since resumed, so confirm the current status for this country before any recruitment.',
      'Private agencies, including Aama Care, cannot place workers in Israel under this route.', 'Fee arrangements for home-based caregivers were on hold in late 2026 while the two governments negotiated.', 'Training can help candidates prepare for the selection requirements.'],
    sources: [
      { label: 'Fees keep Nepal-Israel deals on hold (Kathmandu Post)', url: 'https://kathmandupost.com/national/2026/09/19/fees-keep-nepal-israel-farm-care-worker-deals-on-hold' },
      { label: 'Israel to recruit 2,300 more caregivers (Kathmandu Post)', url: 'https://kathmandupost.com/national/2026/05/14/israel-to-recruit-2-300-more-nepali-caregivers-for-long-term-care-centres' },
      { label: 'Nepal allows workers to Israel (Kathmandu Post)', url: 'https://kathmandupost.com/national/2026/01/05/nepal-allows-sending-workers-to-israel-s-agriculture-and-caregiving-sectors' },
    ],
  },
  {
    slug: 'canada', name: 'Canada', flag: 'CA', status: 'paused', headline: 'Canada\'s caregiver immigration pilots are paused: what employers and caregivers need to know',
    summary: 'Canada\'s two Home Care Worker Immigration pilots, for child care and home support, are not accepting new applications. Intake is paused until 2030.',
    roles: ['Home child care provider', 'Home support worker'],
    payer: 'Employers in Canada normally pay for the hiring process. No new applications are being accepted under these pilots at present.',
    route: ['Canada paused intake for both pilots from 31 March 2026 to 30 March 2030', 'Employers in Quebec use a different route that needs a Labour Market Impact Assessment', 'Check the official Canadian immigration site for any new pathways'],
    facts: ['The pilots launched on 31 March 2025 and offer permanent residence to qualified home care workers with a job offer.', 'Both application streams (workers in Canada and applicants outside Canada) are closed.'],
    watch: ['Do not pay anyone who promises a Canadian caregiver visa during the pause.', 'We will update this page if Canada reopens a caregiver pathway.'],
    sources: [
      { label: 'Home Care Worker Immigration pilots, employers (IRCC)', url: 'https://www.canada.ca/en/immigration-refugees-citizenship/services/immigrate-canada/caregivers/home-care-worker-immigration-pilots/employers.html' },
      { label: 'Canada pauses home care worker PR pilots (Business Standard)', url: 'https://www.business-standard.com/immigration/canada-pauses-home-care-worker-pr-pilots-no-new-applications-in-2026-125122200185_1.html' },
    ],
  },

  {
    slug: 'germany', name: 'Germany', flag: 'DE', status: 'preparing', headline: 'Hire Nepali nursing trainees and care assistants for Germany',
    summary: 'Germany is open to non-EU applicants for paid vocational nursing training (Pflegeausbildung) and for care-assistant work. German language is the main hurdle, and a German private-recruitment rule may apply to Nepal, so the route needs careful checking before any placement.',
    roles: ['Nursing trainee in a three-year paid vocational programme (Pflegefachfrau / Pflegefachmann)', 'Care assistant (Pflegehilfe) in nursing homes and care services'],
    payer: 'The German care employer signs the training or employment contract and pays the trainee or worker. The recruitment cost should sit with the employer, not the candidate.',
    route: [
      'A German employer or training provider offers a signed training contract',
      'The candidate reaches the required German level. For the training visa this is normally B1, and some federal states or schools require B2',
      'The candidate applies for a vocational training visa (Section 16a of the Residence Act) at the German embassy in Kathmandu, with the contract, training plan and documents',
      'For nursing training, the candidate provides an intermediate school-leaving certificate, a certificate of good conduct and a medical certificate (which can follow after arrival)',
      'For care-assistant work, the Federal Employment Agency must approve the job, and the worker needs a recognised assistant qualification or German assistant training',
    ],
    facts: [
      'Nursing trainees from outside the EU need a visa or residence permit for vocational training under Section 16a.',
      'The language requirement is German at B1 or B2 depending on the federal state where training takes place.',
      'The German embassy visa fee is the equivalent of 75 euros in rupees, and the language certificate must be presented with the visa application.',
      'Germany runs government-backed ethical recruitment programmes for nurses from several countries. The official programme pages we read do not name Nepal, so Nepali candidates currently rely on employer-led and training routes. Germany and Nepal signed a skilled-worker cooperation statement in 2023, so the situation may change.',
    ],
    watch: [
      'Check the WHO health-workforce list first. German law bars private agencies from recruiting people from listed countries for healthcare and nursing jobs, including nursing-training placements. Only the Federal Employment Agency may do so. The list was last updated in 2023 and a revision is due in 2026. The German source we read does not say whether Nepal is on it, so confirm with the Federal Employment Agency before recruiting.',
      'Confirm with Nepal\'s Department of Foreign Employment what approvals apply to Nepali workers going to Germany.',
      'Language courses and exams are separate costs for candidates. They should be openly priced, and candidates should be free to use any recognised provider.',
      'Do not promise visas, jobs or qualification recognition. Decisions belong to German authorities.',
    ],
    model: [
      'Candidates pay no recruitment or placement fee.',
      'German language courses are a separate paid education service from Aama Care Academy, priced openly before anyone enrols. They are not a condition of being introduced to an employer.',
      'Candidates may use any recognised language provider, and exams are taken with independent examiners.',
      'We never hold passports or documents, and we never take a share of a candidate\'s training pay.',
      'This route is in preparation. We do not place candidates in Germany until the legal checks above are completed.',
    ],
    sources: [
      { label: 'Nursing and care professionals: rules (Make it in Germany)', url: 'https://www.make-it-in-germany.com/en/looking-for-foreign-professionals/entering/admission-labour-market/nursing-and-care-professionals' },
      { label: 'Vocational training visa, German Embassy Kathmandu', url: 'https://kathmandu.diplo.de/np-en/service/01-VisaEinreise/-/2305548' },
      { label: 'Recruitment of skilled workers from Nepal (German Labour Ministry)', url: 'https://www.bmas.de/EN/Services/Press/recent-publications/2023/recruitment-of-skilled-workers-from-nepal.html' },
    ],
  },
  {
    slug: 'ireland', name: 'Ireland', flag: 'IE', headline: 'Hire Nepali healthcare assistants and nurses for Ireland',
    summary: 'Ireland issues employment permits to non-EEA workers. Healthcare assistants and home support workers can use the General Employment Permit at a lower salary threshold. Nurses must also be registered with the Nursing and Midwifery Board of Ireland (NMBI) before they can practise.',
    roles: ['Healthcare assistant (HCA)', 'Home support worker', 'Registered nurse (after NMBI registration)'],
    payer: 'The Irish employer applies for or sponsors the permit and pays the worker. Our approach is no recruitment fee for workers.',
    route: [
      'The employer advertises the job and runs a Labour Market Needs Test, unless an exemption applies',
      'The employment permit application is made to the Department of Enterprise, Trade and Employment. Applications must be received at least 12 weeks before the proposed start date',
      'Once the permit is granted, the worker applies for the entry visa, if required, and travels',
      'Nurses: apply to NMBI for recognition of qualifications, then complete any required adaptation and assessment programme or aptitude test, and show English language competence',
    ],
    facts: [
      'For healthcare assistants and home support workers, the General Employment Permit minimum is 32,691 euros a year, with a minimum hourly rate of 16.12 euros. The standard threshold is 36,605 euros.',
      'The 50:50 rule applies: at the time of application, at least half of the employer\'s staff must be EEA nationals, with limited exceptions.',
      'Occupations on the Ineligible List cannot receive a permit regardless of salary.',
      'All nurses and midwives practising in Ireland must be on the NMBI Register.',
      'NMBI published new guidance in June 2024 for internationally educated nurses completing an adaptation and assessment programme.',
    ],
    watch: [
      'Salary thresholds change, usually each year. Confirm the current figure on the Department\'s website.',
      'Employers commonly ask healthcare assistants to hold, or to complete within a set time, a QQI Level 5 healthcare support qualification. Confirm this with each employer.',
      'Nurse registration is a long process. Do not promise timelines or outcomes to candidates.',
      'Confirm with Nepal\'s Department of Foreign Employment what approvals apply to Nepali workers going to Ireland.',
    ],
    sources: [
      { label: 'General Employment Permit (Department of Enterprise, Trade and Employment)', url: 'https://enterprise.gov.ie/en/what-we-do/workplace-and-skills/employment-permits/permit-types/general-employment-permit/' },
      { label: 'Nurses qualified outside the EU (NMBI)', url: 'https://www.nmbi.ie/Registration/Qualified-outside-the-EU/Application-Process/Outcomes-of-Assessment/Compensation-Measures/Adaptation-Guidance-Documents-(Nurses)' },
      { label: 'NMBI guidance for internationally educated nurses, June 2024', url: 'https://www.nmbi.ie/News/News/New-Guidance-for-Internationally-Educated-Nurses-P' },
    ],
  },
  {
    slug: 'greece', name: 'Greece', flag: 'GR', headline: 'Hire Nepali caregivers and domestic helpers for Greece',
    summary: 'Greece recruits non-EU workers through an employer-led invitation procedure within set quotas. Caregivers for the elderly and people with disabilities, and domestic helpers, have appeared in Greek quota plans, but quotas and rules change often.',
    roles: ['Caregiver for elderly or disabled people', 'Domestic helper'],
    payer: 'The Greek employer files the application and signs the contract. Our approach is no recruitment fee for workers.',
    route: [
      'The employer applies to the Decentralised Administration where it lives, with a work contract of at least one year and a tax certificate showing it can pay the salary',
      'Approval is given for a named worker, if the specialty is on the quota list and the quota is not yet used',
      'The approval goes to the Greek consulate, which tells the worker to sign the contract and receive the national visa',
      'After arrival, the worker applies for the residence permit before the visa expires',
    ],
    facts: [
      'A national visa for employment and a residence permit for employment are both required.',
      'A joint ministerial decision sets the maximum number of salaried jobs by region and specialty.',
      'The initial residence permit application fee is 300 euros. The permit is valid for two years, then renewed for three.',
      'Law 5275/2026 took effect in February 2026 and merged the work and residence permit steps into a single application for most categories.',
    ],
    watch: [
      'Confirm that caregiver or domestic-helper specialties are open in the current quota decision before recruiting.',
      'Rules changed in 2026. Check the latest with a Greek immigration lawyer or the Greek mission.',
      'Nepal restricts migration for domestic work. Confirm with the Department of Foreign Employment what is allowed before any recruitment.',
    ],
    sources: [
      { label: 'Employed worker in Greece (EU Immigration Portal)', url: 'https://home-affairs.ec.europa.eu/policies/migration-and-asylum/eu-immigration-portal/employed-worker-greece_en' },
      { label: 'Law 5275/2026: employer guide (Global Law Experts)', url: 'https://globallawexperts.com/hiring-foreign-workers-greece/' },
      { label: 'Greece opens jobs for foreigners, including elderly care (The National Herald)', url: 'https://www.thenationalherald.com/greece-hiring-89000-foreigners-in-agriculture-food-elderly-care/' },
    ],
  },

  {
    slug: 'italy', name: 'Italy', flag: 'IT', status: 'preparing', headline: 'Hire a Nepali family carer, babysitter or domestic helper for Italy',
    summary: 'Italy has one of Europe\'s largest dedicated quotas for family carers (badanti), babysitters and domestic helpers. Italian families apply for the worker, and there is also an out-of-quota channel for carers of people over 80 and of people with disabilities.',
    roles: ['Live-in or live-out carer for an elderly person', 'Carer for a person with disabilities', 'Babysitter or nanny', 'Domestic helper'],
    payer: 'The Italian family is the employer and applies for the worker. Recruitment cost should sit with the employer or family, not the worker.',
    route: [
      'The Italian family applies for a work authorisation (nulla osta) at the Single Desk for Immigration, directly or through an employers\' association or an employment agency',
      'For the quota channel, applications are submitted on the click day set for the year. For the out-of-quota channel, there is no click day, and the Labour Inspectorate checks the family\'s income and procedures first',
      'After approval, the worker applies for the entry visa at the Italian mission and travels',
      'After arrival, the worker signs the residence contract and applies for the residence permit',
    ],
    facts: [
      'The 2026 to 2028 flows decree provides 13,600 places in 2026, 14,000 in 2027 and 14,200 in 2028 for family assistance and care workers. The 2026 click day was 18 February.',
      'A separate out-of-quota channel allows up to 10,000 entries a year in 2026 to 2028 for carers of people over 80 and of people with disabilities, and it also covers babysitters for children up to six.',
      'The work authorisation is not issued automatically. The Labour Inspectorate checks the employer\'s income and compliance first.',
      'Under the out-of-quota channel, the worker may only do family care for the first 12 months, and changing employer in that period needs authorisation.',
      'Article 23 of the Italian immigration framework lets workers who complete vocational, language and civic training programmes approved by Italy\'s Ministry of Labour enter and be recruited outside the annual quotas.',
    ],
    watch: [
      'Only training programmes approved by Italy\'s Ministry of Labour count under Article 23. We do not claim this status until a programme is approved.',
      'The sources we read do not state a formal language requirement, but families expect workable Italian. Confirm current rules with an Italian immigration lawyer.',
      'Quotas, click days and the out-of-quota channel are set year by year and may be amended.',
      'The sources we read do not say whether Italy has nationality-specific arrangements for Nepal. Confirm this with the Italian embassy.',
      'Confirm with Nepal\'s Department of Foreign Employment what approvals apply to Nepali workers going to Italy. Nepal also restricts migration for domestic work.',
    ],
    model: [
      'Candidates pay no recruitment or placement fee.',
      'Italian language courses are a separate paid education service from Aama Care Academy, priced openly before anyone enrols and never a condition of meeting an employer.',
      'Candidates may use any recognised language provider.',
      'We never hold passports or documents.',
      'This route is in preparation. We do not place candidates in Italy until the legal checks above are completed.',
    ],
    sources: [
      { label: 'Flows decree 2026 to 2028, care and domestic quotas (OECD International Migration Outlook 2026)', url: 'https://www.oecd.org/en/publications/international-migration-outlook-2026_a9eab36b-en/full-report/italy_2382ab15' },
      { label: 'Extra-EU carers, babysitters and domestic helpers: channels (Il Sole 24 Ore)', url: 'https://en.ilsole24ore.com/art/carers-babysitters-and-domestic-helpers-outside-the-eu-plus-recruitment-channels-AHlotRkC' },
      { label: 'Family-care quotas allocated, click day 18 February (Italian Ministry of Labour)', url: 'https://lavoro.gov.it/notizie/pagine/flussi-2026-attribuite-le-quote-per-gli-ingressi-dei-lavoratori-nel-settore-dell-assistenza-familiare-click-day-il-18-febbraio' },
    ],
  },

  {
    slug: 'australia', name: 'Australia', flag: 'AU', status: 'preparing', headline: 'Hire Nepali aged care and disability support workers for Australia',
    summary: 'Australia is short of aged care workers. Direct care roles are not on the standard skilled occupation list, so employers sponsor them through the Aged Care Industry Labour Agreement. Only approved aged care providers can use it, and workers need a relevant Certificate III or equivalent, a skills assessment and English.',
    roles: ['Aged or disabled carer', 'Nursing support worker', 'Personal care assistant'],
    payer: 'The Australian aged care provider is the sponsor. It nominates the worker and pays the sponsorship costs. Our approach is no recruitment fee for workers.',
    route: [
      'The Australian provider holds, or applies for, an Aged Care Industry Labour Agreement with the Department of Home Affairs',
      'The provider nominates a named worker for one of the covered care occupations',
      'The worker shows a relevant Certificate III or equivalent qualification, passes a skills assessment, and meets the English requirement',
      'The worker applies for the Skills in Demand visa (subclass 482, Labour Agreement stream), or later the permanent Employer Nomination Scheme visa (subclass 186) where eligible',
    ],
    facts: [
      'The Aged Care Industry Labour Agreement lets employers sponsor aged and disabled carers, nursing support workers and personal care assistants, roles that normally fall below the standard skill and salary levels.',
      'The Australian health department says it is looking for a Certificate III minimum in a relevant field, which can be obtained overseas.',
      'The occupations covered are Aged or Disabled Carer (423111), Nursing Support Worker (423312) and Personal Care Assistant (423313).',
      'Home Affairs gives nominations and visa applications under the agreement priority processing, though skill, experience, English, health and character requirements still apply.',
      'Published guidance from the agreement\'s launch period listed an English level of IELTS 5.0 (4.5 for culturally and linguistically diverse providers) and a minimum salary of AUD 51,222 or the market rate, whichever is higher. These figures change, so confirm the current ones.',
    ],
    watch: [
      'These roles are not on the Core Skills Occupation List, so a worker cannot use the standard Skills in Demand route. The employer must hold the labour agreement.',
      'A skills assessment decides whether an overseas qualification is accepted. A course taught in Nepal is not automatically recognised in Australia. Check with the assessing authority before promising anything.',
      'Only Australian training providers can issue Australian qualifications. Describe Nepal-based courses as "based on" the Australian framework unless a registered Australian provider awards the qualification.',
      'Confirm with Nepal\'s Department of Foreign Employment what approvals apply to Nepali workers going to Australia.',
      'Do not promise visas, jobs or permanent residency. Decisions belong to the Australian authorities.',
    ],
    model: [
      'Candidates pay no recruitment or placement fee.',
      'English test preparation is a separate paid education service from Aama Care Academy, priced openly and never a condition of meeting an employer.',
      'Candidates may use any recognised test provider.',
      'We never hold passports or documents.',
      'This route is in preparation. We do not place candidates in Australia until the legal and skills-assessment checks above are completed.',
    ],
    sources: [
      { label: 'Aged care Industry Labour Agreement (Australian Department of Health)', url: 'https://www.health.gov.au/resources/webinars/aged-care-industry-labour-agreement' },
      { label: 'Skills in Demand visa, subclass 482 (Department of Home Affairs)', url: 'https://immi.homeaffairs.gov.au/visas/getting-a-visa/visa-listing/temporary-skill-shortage-482' },
      { label: 'Skilled visa pathways for carer roles (Australian Parliament document)', url: 'https://www.aph.gov.au/DocumentStore.ashx?id=7cd452cd-13e7-43da-804e-a8b56aa55bd2' },
    ],
  },

  {
    slug: 'new-zealand', name: 'New Zealand', flag: 'NZ', status: 'preparing', headline: 'Hire Nepali aged care and disability support workers for New Zealand',
    summary: 'New Zealand employers can hire overseas care workers through the Accredited Employer Work Visa. Care workers who stay in the sector can later qualify for residence through the Care Workforce Work to Residence Visa. Only employers accredited by Immigration New Zealand can hire this way.',
    roles: ['Aged or disabled carer', 'Residential care officer', 'Disability services officer', 'Nursing support worker', 'Personal care assistant'],
    payer: 'The New Zealand employer must be accredited and must not pass recruitment costs on to Accredited Employer Work Visa workers. Our approach is no recruitment fee for workers.',
    route: [
      'The New Zealand employer holds accreditation with Immigration New Zealand',
      'The employer completes a Job Check for the role and offers the worker full-time work',
      'The worker shows the experience or qualification the role needs and applies for the Accredited Employer Work Visa',
      'After 24 months in an eligible care job at the required pay rate, the worker may apply for the Care Workforce Work to Residence Visa, if they meet the age and other conditions',
    ],
    facts: [
      'The Accredited Employer Work Visa needs an offer of full-time work from an accredited employer, and the worker must meet the skill requirements for the job.',
      'Immigration New Zealand says a worker needs 2 years of relevant work experience or a level 4 or higher qualification on the New Zealand Qualifications Framework. Check the current rule for the exact role.',
      'The employer must not pass recruitment costs on to the worker. This matches how Aama Care works.',
      'The Care Workforce Work to Residence Visa lets eligible care workers apply for residence after 24 months of care work in New Zealand. The worker must be 55 or younger and paid at least the care workforce wage rate.',
      'Eligible care jobs include aged or disabled carer, residential care officer, disability services officer, Māori health assistant (kaiawhina hauora), nursing support worker, personal care assistant and therapy aide.',
      'From 1 June 2026, some workers in skill level 3 jobs may need to show proof of English. Check the current rule for each role.',
    ],
    watch: [
      'Immigration New Zealand changes these rules often, and some instructions carry changed effective dates in 2026. Confirm the current rules and pay rate before advising anyone.',
      'The employer must be accredited. Never place a worker with an employer that is not.',
      'Do not promise residence. The care workforce route needs 24 months of eligible work and meeting every condition.',
      'Confirm with Nepal\'s Department of Foreign Employment what approvals apply to Nepali workers going to New Zealand.',
      'Do not promise visas or jobs. Decisions belong to Immigration New Zealand and the employer.',
    ],
    model: [
      'Candidates pay no recruitment or placement fee.',
      'English test preparation is a separate paid education service from Aama Care Academy, priced openly and never a condition of meeting an employer.',
      'Candidates may use any recognised test provider.',
      'We never hold passports or documents.',
      'This route is in preparation. We do not place candidates in New Zealand until the legal checks above are completed.',
    ],
    sources: [
      { label: 'Accredited Employer Work Visa (Immigration New Zealand)', url: 'https://www.immigration.govt.nz/aewv' },
      { label: 'Care Workforce Work to Residence Visa (Immigration New Zealand)', url: 'https://www.immigration.govt.nz/visas/care-workforce-work-to-residence-visa' },
      { label: 'Care workforce and transport sector pathway to residence (Immigration New Zealand)', url: 'https://www.immigration.govt.nz/live/resident-visas-to-live-in-new-zealand/skilled-residence-pathways-in-new-zealand/care-workforce-and-transport-sector-pathway-to-residence' },
    ],
  },
];
