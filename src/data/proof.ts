// Social proof. Add REAL entries only; empty lists hide the sections automatically.
export interface Testimonial { quote: string; name: string; role: string; audience: 'family' | 'diaspora' | 'employer' | 'carer'; consent: true; }
export interface TeamMember { name: string; role: string; bio: string; photo?: string; }

// Example shape (do not publish until real and consented):
// { quote: '...', name: 'First name, area', role: 'Mother of two, Lazimpat', audience: 'family', consent: true }
export const testimonials: Testimonial[] = [];
export const team: TeamMember[] = [];
// Add real numbers as they become true, e.g. { value: '250+', label: 'Carers trained' }
export const liveNumbers: { value: string; label: string }[] = [];
