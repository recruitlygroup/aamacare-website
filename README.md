# Aama Care website

Astro static site for Aama Care (care agency and training academy, Nepal).

## Run
```
npm install
npm run dev      # http://localhost:4321
npm run build    # outputs to dist/
```

## Before launch
- Fill in `src/data/site.ts`: WhatsApp number, phone, email, social links. Empty values hide automatically.
- Add real photos of trainees (with consent) to the home page and course pages.
- Have a lawyer review `src/pages/privacy.astro` and `src/pages/terms.astro`.
- Confirm pricing, course lengths and fees before publishing; the site does not invent them.
- Re-check country pages (`src/data/countries.ts`) every few months; rules change.

## How pages scale
Pages are generated from data files, so adding a page means adding data:
- `src/data/services.ts`, `areas.ts`, `countries.ts`, `courses.ts`
- Blog posts: add a Markdown file to `src/content/blog/`
- Every new page needs real, specific information. Avoid mass-producing near-identical pages; search engines penalise thin content.

## Roadmap to 500 pages
Service-by-area pages (only where you place carers), caregiver profiles with consent, job listings, institute and course pages, more country guides, 100+ guides, and Nepali versions of the best pages.
