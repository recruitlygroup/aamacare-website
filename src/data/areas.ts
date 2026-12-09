export interface Area { slug: string; name: string; district: string; blurb: string; note: string; }

export const areas: Area[] = [
  { slug: 'lazimpat', name: 'Lazimpat', district: 'Kathmandu', blurb: 'A central neighbourhood with many embassies, offices and expat households.', note: 'Popular with diplomatic and NGO families who often need English-speaking nannies and housekeepers.' },
  { slug: 'baluwatar', name: 'Baluwatar', district: 'Kathmandu', blurb: 'A quiet residential area near several diplomatic residences.', note: 'Many families here look for experienced live-in or full-day carers.' },
  { slug: 'maharajgunj', name: 'Maharajgunj', district: 'Kathmandu', blurb: 'A residential area close to the Teaching Hospital and universities.', note: 'Useful for families who need elderly care with easy access to hospital visits.' },
  { slug: 'budhanilkantha', name: 'Budhanilkantha', district: 'Kathmandu', blurb: 'A calmer northern valley area with larger homes and school communities.', note: 'Many families prefer live-in or full-day nannies because of travel distance.' },
  { slug: 'jawalakhel', name: 'Jawalakhel', district: 'Lalitpur', blurb: 'A busy Lalitpur neighbourhood with a mix of local and international families.', note: 'Well connected for school runs and part-time help.' },
  { slug: 'pulchowk', name: 'Pulchowk', district: 'Lalitpur', blurb: 'A central Lalitpur area close to international organisations and campuses.', note: 'Frequently chosen by staff of international organisations.' },
  { slug: 'sanepa', name: 'Sanepa', district: 'Lalitpur', blurb: 'A residential Lalitpur neighbourhood popular with expats and returnees.', note: 'Good for nanny and housekeeper placements with flexible hours.' },
  { slug: 'kupondole', name: 'Kupondole', district: 'Lalitpur', blurb: 'A central Lalitpur area with homes, offices and cafes.', note: 'Easy to reach from across the valley for day carers.' },
  { slug: 'boudha', name: 'Boudha', district: 'Kathmandu', blurb: 'The area around Boudhanath Stupa, home to a large international community.', note: 'Many long-term residents look for dependable housekeepers and nannies.' },
  { slug: 'bhaisepati', name: 'Bhaisepati', district: 'Lalitpur', blurb: 'A growing southern Lalitpur area with newer housing communities.', note: 'Growing demand for live-in and full-day family carers.' },
  { slug: 'bhaktapur', name: 'Bhaktapur', district: 'Bhaktapur', blurb: 'The historic city east of Kathmandu.', note: 'Elderly care for families who live abroad is common here.' },
  { slug: 'pokhara', name: 'Pokhara', district: 'Kaski', blurb: 'Nepal\'s lakeside city and a growing home for returnees and expats.', note: 'Ask us about availability; we place carers in Pokhara on request.' },
];
