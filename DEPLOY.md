# Deploying Aama Care

The site is static, so any static host works. Recommended: Cloudflare Pages (free).

## Cloudflare Pages
1. Cloudflare dashboard > Workers & Pages > Create > Pages > Connect to Git.
2. Choose `recruitlygroup/aamacare-website`.
3. Framework preset: Astro. Build command: `npm run build`. Output directory: `dist`.
4. Environment variable: `NODE_VERSION` = `22`.
5. Deploy, then add the custom domain `aamacare.com` under Custom domains.

## Netlify (alternative)
Import the repo. `netlify.toml` already sets the build command, output folder and headers.

## After launch
- Add the site to Google Search Console and submit `https://aamacare.com/sitemap-index.xml`.
- Create a Google Business Profile for Aama Care in Kathmandu.
- Fill in `src/data/site.ts` (WhatsApp, phone, email) and redeploy.
