import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

export default defineConfig({
  site: 'https://aamacare.com',
  trailingSlash: 'always',
  integrations: [
    sitemap({
      filter: (page) => !page.includes('/portal/') && !page.includes('/vacancies/view/'),
      i18n: { defaultLocale: 'en', locales: { en: 'en', ne: 'ne' } },
    }),
  ],
});
