# RILSSHOT website starter

A responsive photography/modeling portfolio plus a private admin workspace. The admin can upload multiple images, organise them into Portraits, Weddings, Client Stories and Modeling, keep client images private by default, and publish selected images to the public portfolio.

## Important: this is a deployable starter, not a live website yet

It needs a Supabase project for authentication and private image storage, and a hosting account/domain to publish it. No domain has been purchased and no hosting has been activated.

## 1. Create the private image library

1. Create a project at https://supabase.com/.
2. In **Project Settings → API**, copy the Project URL and `anon` / publishable key.
3. Open **SQL Editor**, paste all of `schema.sql`, and run it.
4. In **Authentication → Users**, create your own user with your email and a strong password. Keep public sign-ups disabled.
5. Copy that user's UUID and run the final `insert into public.admin_users...` statement at the bottom of `schema.sql`, replacing the placeholder with your UUID.
6. Put your Project URL and anon key into the two constants at the top of `app.js`.

The image bucket is private. Public visitors can view only images that you explicitly publish; client images remain private by default. Do not put a Supabase `service_role` key in this website.

## 2. Preview locally

Because the app uses browser ES modules, serve this folder from a local web server (not by opening `index.html` as a file). For example, with Node.js installed:

```bash
npx serve .
```

Open the local URL printed by the command. Sign in through **ADMIN LOGIN**.

## 3. Publish the site

Upload the folder to a static hosting provider such as Netlify, Vercel or Cloudflare Pages. Connect a domain you own in that provider's domain settings and follow its DNS instructions. The site can be hosted without buying the domain from the same company.

Suggested domain to check: `rilsshot.com` (availability is not confirmed). Compare renewal prices before paying, not only first-year promotional prices.

## Current scope and next steps

- Public portfolio galleries: Portraits, Weddings, Client Stories, Modeling.
- Private admin login, multiple-image upload, gallery filter, publish/unpublish controls.
- Client photographs are private in the library unless you explicitly publish them.
- This starter does not yet include individual password-protected client share links, client download controls, automated image resizing, or a booking/payment system. Those should be added before using it as a full client-delivery platform.
