# artistmithu.com

Website of painter Tanvirul Islam Mithu. Plain static HTML generated from a Supabase catalogue, hosted on Cloudflare Pages.

## How it fits together
- **Supabase** (project `artistmithu`): artworks, images (Storage bucket `artworks`), chapters, enquiries, newsletter subscribers, client links. Schema: `supabase/001_init.sql`.
- **`build.mjs`**: reads published works from Supabase and writes `dist/` (home, works with size/chapter/status filters, one page per work, chapters, about, contact, client room `/c/?t=…`, sitemap, redirects from the old WordPress URLs). No dependencies.
- **`/admin/`**: studio panel. Log in, edit size/price/status, upload photos, mark sold, answer enquiries, create private client links, and press "Publish" to rebuild the site.
- **PWA**: `manifest.webmanifest` + `sw.js` make the site installable on phones ("Add to Home screen").

## Cloudflare Pages settings
- Framework preset: None
- Build command: `npm run build`
- Output directory: `dist`
- Environment variables (optional): `WHATSAPP_NUMBER` (e.g. `8801XXXXXXXXX`)

## Publish button
Create a deploy hook in Cloudflare Pages (Settings → Builds → Deploy hooks) and save it as the Supabase Edge Function secret `CF_DEPLOY_HOOK`. The admin "Publish" button calls the `rebuild-site` function, which checks the user is an admin and triggers the hook.

## Make yourself admin
1. Supabase → Authentication → Users → Add user (email + password).
2. SQL editor: `insert into admins (user_id) select id from auth.users where email = 'YOUR_EMAIL';`

## Local test without network
`FIXTURE=snapshot.json node build.mjs` builds from a saved JSON snapshot (`{series, works, images, exhibitions}`).

## হিসাব (accounts) tab
The studio panel has a private "হিসাব" tab: monthly income and spending with a daily chart and category totals, পাওনা/দেনা (money owed to or by the artist), projects with an optional budget (e.g. বাড়ি বানানো, যশোরের খরচ), and an import box that takes pasted CSV/JSON (for moving data over from the old "আমার দিন" page). Data lives in the admin-only `ledger` and `ledger_projects` tables; run `supabase/013_ledger.sql` once in the SQL editor before using it. Nothing from it is ever built into the public site.

## Login
The admin login keeps the session in the browser (refreshed automatically), so each device stays logged in until "লগআউট". Options: Google, an emailed login link (the address is remembered on the device), or password.
To turn on Google: create an OAuth client (Web) in Google Cloud Console with the redirect URI `https://msbgnvltxoxrnvuriiez.supabase.co/auth/v1/callback`, then paste its Client ID and secret in Supabase → Authentication → Sign In / Providers → Google. In Supabase → Authentication → URL Configuration, add `https://artistmithu.com/admin/` to Redirect URLs. A Google account with the same email as the admin user links to it automatically.

## Visitor counter
Every public page adds one view through the `count_view` database function, and the footer shows the running totals ("এ পর্যন্ত N জন দর্শক · M বার দেখা হয়েছে · আজ X বার"). The studio panel's "ভিজিটর" tab shows today, last 7 and 30 days, a daily chart and the most-viewed pages. Only daily totals per page are stored (no IP, cookie id or device details); a "visitor" is a browser that has not been to the site before. Bots and link previews are skipped. Run `supabase/014_page_views.sql` once in the SQL editor; until then the footer simply shows nothing.

## 3D show (/3d/)
`gallery3d/basilica.html` is a three.js page: a dark, candle-lit basilica that walks the visitor in slowly and stops at each work (17 places on the walls).
The artist chooses the works in the studio panel: in প্রদর্শনী, open a show, tick its works (the order of ticking is the order on the walls) and tick "৩ডি গ্যালারিতে দেখাও", then Publish.
Each such show gets `/shows/<slug>/3d/` (its first 17 works that have a photo; at least 3 needed) and a button on its show page; `/3d/` is the newest of them.
To grow a show, tick more works and Publish again; for a new show, make a new show and tick ৩ডি.
With no show ticked, `/3d/` falls back to up to 17 works chosen automatically (featured first, then newest; prints and self-portraits left out).
Each work's size on the wall comes from its height and width in cm. Run `supabase/015_show_3d.sql` once in the SQL editor to get the ৩ডি tick box and the fields for the opening-screen text (শুরুর শিরোনাম / লেখা).
Paintings are drawn unlit, so their colours stay as photographed. Visitors can set picture and room light (আলো), walk with the mouse wheel, click a work to walk to it, click the floor to walk there, and click the right or left side of the screen to step to the next or previous work. The floor is dark matte marble by default; visitors can switch it (মেঝে). ＋ জুম / － narrow the camera view to look closer. The tour goes down the left aisle, round the apse and back up the right aisle.
