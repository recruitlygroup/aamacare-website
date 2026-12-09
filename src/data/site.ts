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
  // Lead capture. Create a free Formspree form (formspree.io) or Web3Forms key and paste it here.
  // Formspree: formEndpoint = 'https://formspree.io/f/xxxxxxx'. Web3Forms: formEndpoint = 'https://api.web3forms.com/submit' and formAccessKey = 'your-key'.
  formEndpoint: 'https://api.web3forms.com/submit',
  formAccessKey: '9b7a3b88-ff92-407c-b6f4-808e7c5365d8',
  // Cloudflare Web Analytics token (dash.cloudflare.com > Analytics > Web Analytics) and Google Search Console verification code.
  analyticsToken: '',
  searchConsoleVerification: '',
  // Company details shown in the footer when filled in.
  registrationNo: '',
  panNo: '',
  // Supabase lead storage (optional). Project URL and PUBLISHABLE key only. Never put a secret/service key here.
  supabaseUrl: 'https://qzcherrtnklpjgedwmmn.supabase.co',
  supabaseKey: 'sb_publishable_Q_XejGzYnirNm4G34qMrxg_61470zLq',
  leadEmail: 'aamacarepvtltd@gmail.com',
  social: { instagram: '', facebook: '', tiktok: '', linkedin: '' },
  verified: 'December 2026',
};

export function waLink(message: string): string {
  if (!site.whatsapp) return '/contact/';
  return `https://wa.me/${site.whatsapp}?text=${encodeURIComponent(message)}`;
}
