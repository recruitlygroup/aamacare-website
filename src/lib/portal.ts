import { createClient } from '@supabase/supabase-js';
import { site } from '../data/site';

export const sb = createClient(site.supabaseUrl, site.supabaseKey, {
  auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true },
});

export const esc = (v: unknown): string =>
  String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c] as string));

export const nl = (v: unknown): string => esc(v).replace(/\n/g, '<br>');

export async function requireUser(): Promise<{ id: string; email: string; role: 'employer' | 'admin' } | null> {
  const { data } = await sb.auth.getSession();
  const user = data.session?.user;
  if (!user) return null;
  const { data: p } = await sb.from('profiles').select('role,email').eq('id', user.id).maybeSingle();
  return { id: user.id, email: user.email || p?.email || '', role: (p?.role as 'employer' | 'admin') || 'employer' };
}

export function signOutButton(el: HTMLElement | null) {
  el?.addEventListener('click', async () => { await sb.auth.signOut(); location.href = '/portal/'; });
}

export const statusLabel: Record<string, string> = {
  draft: 'Draft', pending_review: 'Waiting for review', changes_requested: 'Changes requested',
  approved: 'Approved', rejected: 'Rejected', closed: 'Closed',
  pending: 'Waiting for verification', verified: 'Verified',
};

export const money = (v: any) => {
  const min = v.salary_min, max = v.salary_max;
  if (!min && !max) return 'Not stated';
  const range = min && max && min !== max ? `${min} to ${max}` : `${min || max}`;
  return `${v.currency || ''} ${range}${v.salary_period ? ' per ' + v.salary_period : ''}`.trim();
};
