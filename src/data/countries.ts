export interface Country {
  status?: 'open' | 'government-only' | 'paused';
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
    watch: ['Working without a permit is illegal and brings fines for the employer and risks for the worker.', 'Check current document requirements with a Turkish immigration lawyer.'],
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
    payer: 'The employer applies for the permit; our approach is a zero-fee model for workers.',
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
    payer: 'Practice varies; many workers currently pay for their own placement. We recommend an employer-paid, zero-fee model.',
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
    watch: ['Private agencies, including Aama Care, cannot place workers in Israel under this route.', 'Fee arrangements for home-based caregivers were on hold in late 2026 while the two governments negotiated.', 'Training can help candidates prepare for the selection requirements.'],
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
];
