export type Lang = 'en' | 'ne';
export const t = {
  en: {
    nav: [
      ['Hire a carer', '/services/'],
      ['Care for parents in Nepal', '/care-for-parents-in-nepal/'],
      ['Hire from Nepal', '/hire-from-nepal/'],
      ['Academy', '/academy/'],
      ['Work with us', '/work-with-us/'],
      ['Blog', '/blog/'],
    ] as [string, string][],
    cta: 'Request a carer',
    skip: 'Skip to content',
    switchLabel: 'नेपाली',
    switchTo: '/ne/',
    footTag: 'Care like family.',
  },
  ne: {
    nav: [
      ['सेवाहरू', '/ne/services/'],
      ['आमाबुबाको हेरचाह', '/ne/care-for-parents/'],
      ['एकेडेमी', '/ne/academy/'],
      ['हाम्रो बारेमा', '/ne/about/'],
      ['प्रतिज्ञा', '/ne/promise/'],
      ['काम गर्नुहोस्', '/ne/work-with-us/'],
      ['सम्पर्क', '/ne/contact/'],
    ] as [string, string][],
    cta: 'केयरगिभर माग्नुहोस्',
    skip: 'मुख्य सामग्रीमा जानुहोस्',
    switchLabel: 'English',
    switchTo: '/',
    footTag: 'परिवारजस्तै हेरचाह।',
  },
};
