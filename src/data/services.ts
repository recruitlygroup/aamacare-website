export interface Service {
  slug: string; title: string; short: string; who: string;
  duties: string[]; how: string; faqs: { q: string; a: string }[];
}

export const services: Service[] = [
  {
    slug: 'nanny', title: 'Nanny', short: 'Trained, background-checked childcare for babies to school-age children.',
    who: 'Families who want a reliable nanny for daily care, school runs and routines at home.',
    duties: ['Feeding, bathing, naps and bedtime routines', 'Play, early learning and screen-time boundaries', 'School and activity pick-ups', 'Child-safe meal preparation and nursery tidying', 'Daily notes for parents'],
    how: 'You tell us your children\'s ages, hours and language needs. We shortlist Aama-certified nannies, arrange interviews, and manage the contract and payroll.',
    faqs: [
      { q: 'Can I interview the nanny first?', a: 'Yes. We arrange an interview and a paid trial day before you decide.' },
      { q: 'What if the nanny is sick or leaves?', a: 'With managed payroll we provide cover. Within 90 days of the start date we provide a free replacement (see our replacement guarantee).' },
    ],
  },
  {
    slug: 'elderly-care', title: 'Elderly care', short: 'Respectful daily care for parents and grandparents, with updates for family abroad.',
    who: 'Families in Nepal, and Nepalis abroad whose parents live in Nepal.',
    duties: ['Personal care: bathing, dressing, mobility help', 'Medication reminders as directed by the family or doctor', 'Meals, hydration and light housework', 'Companionship, walks and hospital visits', 'Regular updates to family members'],
    how: 'We match a trained carer to your parent\'s needs and language, agree the routine with you, and send regular updates, including to children living overseas.',
    faqs: [
      { q: 'Can my family abroad get updates?', a: 'Yes. Updates can go to several family members by WhatsApp, with photos and notes on food, medicine and mood.' },
      { q: 'Do carers give medical treatment?', a: 'No. Carers support daily living and follow the instructions of your doctor. They do not replace nurses or doctors.' },
    ],
  },
  {
    slug: 'newborn-care', title: 'Newborn and mother care', short: 'Support for the first months: feeding, sleep routines and recovery help.',
    who: 'New parents who want experienced help at home after the birth.',
    duties: ['Newborn feeding, burping and sleep routines', 'Bathing and cord and skin care as taught in training', 'Support for the mother\'s rest and recovery', 'Baby laundry and nursery hygiene', 'Night shifts if agreed'],
    how: 'Book before the due date so we can match and meet the carer in advance. Day and night schedules are agreed at the start.',
    faqs: [
      { q: 'When should we book?', a: 'Ideally two to three months before the due date.' },
      { q: 'Is a night carer available?', a: 'Yes, night and day schedules can be arranged depending on availability.' },
    ],
  },
  {
    slug: 'housekeeper', title: 'Housekeeper', short: 'Cleaning, laundry and home routines by trained, vetted housekeepers.',
    who: 'Households and expat families who want a dependable housekeeper.',
    duties: ['Cleaning, laundry and ironing', 'Kitchen help and basic meal preparation', 'Grocery and household supplies', 'Home organisation', 'Guest and festival preparation'],
    how: 'We agree duties and hours in writing, then match a housekeeper who suits your home.',
    faqs: [
      { q: 'Can I hire for a few days a week?', a: 'Yes. See part-time help for flexible hours.' },
      { q: 'Are housekeepers background-checked?', a: 'Yes. Every Aama Care carer is identity-verified with references checked.' },
    ],
  },
  {
    slug: 'live-in-care', title: 'Live-in carer', short: 'A carer who lives in your home for round-the-clock family support.',
    who: 'Families who need a carer available through the day and night.',
    duties: ['Daily care for children or an older relative', 'Agreed rest days and cover arrangements', 'Light housekeeping alongside care', 'Clear room, food and leave arrangements in the contract'],
    how: 'Live-in roles need a clear written agreement on hours, rest and privacy. We help you prepare it and manage payroll and leave.',
    faqs: [
      { q: 'Do live-in carers get days off?', a: 'Yes. Rest days and leave are set in the contract, and we arrange cover.' },
    ],
  },
  {
    slug: 'part-time-help', title: 'Part-time help', short: 'Flexible hours for school pick-ups, weekends and evenings.',
    who: 'Families who need a few hours or a few days a week.',
    duties: ['After-school care and pick-ups', 'Weekend and evening support', 'Short-term cover during travel', 'Regular morning or afternoon shifts'],
    how: 'Tell us your days and hours. We match from our part-time pool and manage the schedule and pay.',
    faqs: [
      { q: 'Is there a minimum number of hours?', a: 'We will confirm minimums when you request a carer.' },
    ],
  },
];
