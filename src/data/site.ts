// Central business settings. Fill these in before launch; empty values are hidden automatically.
export const site = {
  name: 'Aama Care',
  legalName: 'Aama Care Pvt. Ltd.',
  tagline: 'Care like family.',
  url: 'https://aamacare.com',
  // Fill in: digits only with country code, e.g. '97798XXXXXXXX'
  whatsapp: '9779763785913',
  phoneDisplay: '+977 976-3785913',
  email: 'info@aamacare.com.np',
  address: 'Kathmandu, Nepal',
  social: { instagram: '', facebook: '', tiktok: '', linkedin: '' },
  verified: 'December 2026',
};

export function waLink(message: string): string {
  if (!site.whatsapp) return '/contact/';
  return `https://wa.me/${site.whatsapp}?text=${encodeURIComponent(message)}`;
}
