export interface Branch { slug: string; name: string; city: string; area: string; email: string; }

export const branches: Branch[] = [
  { slug: 'kathmandu', name: 'Aama Care Academy Kathmandu', city: 'Kathmandu', area: 'Chabahil Chowk (Ring Road)', email: 'kathmandu@aamacare.com.np' },
  { slug: 'lalitpur', name: 'Aama Care Academy Lalitpur', city: 'Lalitpur', area: 'Lagankhel Bus Park Road', email: 'lalitpur@aamacare.com.np' },
  { slug: 'bhaktapur', name: 'Aama Care Academy Bhaktapur', city: 'Bhaktapur', area: 'Suryabinayak-04, Araniko Highway', email: 'bhaktapur@aamacare.com.np' },
  { slug: 'bharatpur', name: 'Aama Care Academy Bharatpur', city: 'Bharatpur', area: 'Hakim Chowk, Chitwan', email: 'bharatpur@aamacare.com.np' },
  { slug: 'hetauda', name: 'Aama Care Academy Hetauda', city: 'Hetauda', area: 'Buddha Chowk, Makwanpur', email: 'hetauda@aamacare.com.np' },
  { slug: 'banepa', name: 'Aama Care Academy Banepa', city: 'Banepa', area: 'Tindobato, Kavrepalanchok', email: 'banepa@aamacare.com.np' },
  { slug: 'pokhara', name: 'Aama Care Academy Pokhara', city: 'Pokhara', area: 'Prithvi Chowk, Kaski', email: 'pokhara@aamacare.com.np' },
  { slug: 'damauli', name: 'Aama Care Academy Damauli', city: 'Damauli', area: 'Safa Sadak (Vyas), Tanahun', email: 'damauli@aamacare.com.np' },
  { slug: 'biratnagar', name: 'Aama Care Academy Biratnagar', city: 'Biratnagar', area: 'Traffic Chowk, Morang', email: 'biratnagar@aamacare.com.np' },
  { slug: 'itahari', name: 'Aama Care Academy Itahari', city: 'Itahari', area: 'Dharan Road, Sunsari', email: 'itahari@aamacare.com.np' },
  { slug: 'birtamode', name: 'Aama Care Academy Birtamode', city: 'Birtamode', area: 'Mukti Chowk, Jhapa', email: 'birtamode@aamacare.com.np' },
  { slug: 'dharan', name: 'Aama Care Academy Dharan', city: 'Dharan', area: 'Bhanu Chowk, Sunsari', email: 'dharan@aamacare.com.np' },
  { slug: 'nepalgunj', name: 'Aama Care Academy Nepalgunj', city: 'Nepalgunj', area: 'Dhamboji Chowk, Banke', email: 'nepalgunj@aamacare.com.np' },
  { slug: 'butwal', name: 'Aama Care Academy Butwal', city: 'Butwal', area: 'Milanchowk, Rupandehi', email: 'butwal@aamacare.com.np' },
  { slug: 'ghorahi', name: 'Aama Care Academy Ghorahi', city: 'Ghorahi', area: 'Shahid Gate Road, Dang', email: 'ghorahi@aamacare.com.np' },
  { slug: 'janakpur', name: 'Aama Care Academy Janakpur', city: 'Janakpurdham', area: 'Bhanu Chowk, Dhanusha', email: 'janakpur@aamacare.com.np' },
  { slug: 'birgunj', name: 'Aama Care Academy Birgunj', city: 'Birgunj', area: 'Ghantaghar, Parsa', email: 'birgunj@aamacare.com.np' },
  { slug: 'dhangadhi', name: 'Aama Care Academy Dhangadhi', city: 'Dhangadhi', area: 'Chauraha, Kailali', email: 'dhangadhi@aamacare.com.np' },
];

export const batchInfo = {
  starts: 'New batches start on the 1st and 15th of every month.',
  shifts: [
    { name: 'Morning', time: '7:00 AM – 10:00 AM' },
    { name: 'Day', time: '11:00 AM – 2:00 PM' },
    { name: 'Afternoon', time: '2:30 PM – 5:30 PM' },
  ],
};
