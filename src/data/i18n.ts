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
      ['केयरगिभर चाहियो', '/ne/#services'],
      ['आमाबुबाको हेरचाह', '/ne/#abroad'],
      ['एकेडेमी', '/ne/#academy'],
      ['सम्पर्क', '/contact/'],
    ] as [string, string][],
    cta: 'केयरगिभर माग्नुहोस्',
    skip: 'मुख्य सामग्रीमा जानुहोस्',
    switchLabel: 'English',
    switchTo: '/',
    footTag: 'परिवारजस्तै हेरचाह।',
  },
};
