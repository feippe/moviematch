# MovieMatch

MovieMatch is a closed, university-only web app for finding a movie companion.
Students sign up with their university email, swipe on movies, and get matched
with people from their own university who share their taste in films. When both
people accept a match, they can see each other's contact email and plan the
trip to the cinema.

Live site: https://moviematch.feippe.com

## Features

- Sign up with a university email, email verification, login, logout, password reset
- University communities (the email domain decides the community)
- Profile: name, date of birth, sex, photo, and who you want to match with
- Movie swiping (movies come from TMDB and are saved in our own database)
- Matching: same community, preferences fit both ways, and at least 3 movies in common
- Accept or decline a match; the contact email is shown only when both accepted
- Installable app (PWA): works on phones and computers, no app store
- Admin panel: in progress

Not in this release: private chat, group mode, age filter.

## Tech stack

- Front end: HTML, CSS and plain JavaScript (service worker + web app manifest)
- Back end: PHP (JSON API)
- Database: MySQL / MariaDB
- Movie data: TMDB API

## Project structure

```
moviematch/
|-- bin/           command line scripts (movie import)
|-- config/        config.sample.php (copy it to config.php)
|-- database/      schema.sql, numbered migrations, sample-movies.sql, demo-data.sql
|-- docs/          documentation (API contract, screen template)
|-- public_html/   everything the browser can open
|   |-- api/       the JSON API (one file per action)
|   |-- css/ js/   styles and scripts
|   |-- pwa-icons/ app icons for the PWA (see the note below)
|   `-- uploads/   profile photos (not saved in git)
`-- src/           PHP logic (outside the web root, nobody can open it)
```

The icons folder is called `pwa-icons` and not `icons` because XAMPP already has
its own `/icons/` address (C:\xampp\apache\icons) and it hides our folder.

## Requirements

- PHP 8.0 or newer (we use 8.3), with PDO MySQL and cURL turned on
- MySQL or MariaDB
- Apache that reads `.htaccess` files (XAMPP works)
- A free TMDB API key, only if you want to import movies from TMDB.
  Get one at https://www.themoviedb.org (Settings, then API).

## Run it on your computer (XAMPP)

### 1. Get the code and point Apache to `public_html`

1. Clone the repository.
2. Apache must use the `public_html` folder as its document root, because the
   app uses links like `/login.html`. In XAMPP, open `httpd.conf` and change
   `DocumentRoot` and the matching `<Directory>` line to the full path of
   `moviematch/public_html` (use forward slashes). If you want another port,
   change `Listen` too (we use 8082).
3. Restart Apache.

### 2. Create your config file

1. Copy `config/config.sample.php` to `config/config.php`.
2. Fill in your values. This file is ignored by git, so never commit it.

| Setting | What to put |
|---|---|
| `APP_URL` | `http://localhost:8082` (your address and port) |
| `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASS`, `DB_CHARSET` | your database connection (`DB_NAME` is `moviematch`) |
| `MAIL_*` | leave empty on your computer (see "Emails" below) |
| `TMDB_API_KEY` | your TMDB key, or empty if you use the sample movies |
| `APP_ENV` | `local` on your computer, `production` on the server |

The real passwords and keys are in the team worksheet. They are not in this README.

### 3. Create the database

1. In phpMyAdmin, create a database called `moviematch` (collation `utf8mb4_general_ci`).
2. Select it, open the SQL tab and run these files from `database/`, in this order:
   1. `schema.sql`
   2. `003_movies_swipes.sql`
   3. `004_matches.sql`
   4. `005_match_responses.sql`
3. Do **not** run `002_profiles.sql` on a new database. Its changes are already
   in `schema.sql`. It is only for databases made before that file was updated.
4. Check it worked: `SHOW TABLES;` must show `communities`, `email_verifications`,
   `match_responses`, `matches`, `movies`, `password_resets`, `profiles`,
   `settings`, `swipes` and `users`.

### 4. Add movies

Choose one:

- **No TMDB key (fastest):** run `database/sample-movies.sql` (about 100 movies).
  Do it with an empty `movies` table.
- **With a TMDB key:** put the key in `config/config.php`, then run this in a
  terminal from the project folder (the number is how many pages of 20 movies
  to import, from 1 to 20):

  ```
  C:\xampp\php\php.exe bin\import-movies.php 5
  ```

Optional: after the movies are loaded, run `database/demo-data.sql` to get demo
accounts (`demo`, `ana`, `carla`, `dan`, `eva` and `fran` at `feippe.com`, and
`gina@other.edu`) with profiles, swipes and ready-made matches. The demo password
is in the team worksheet. Use it only for testing and demos, and delete the demo
accounts from a real production database when the demo is over.

### 5. Photos folder

Profile photos are saved in `public_html/uploads/photos/`. The folder comes
with the repository and has a `.htaccess` file that blocks PHP files. Apache
must be able to write in it.

### 6. Open the app

Go to `http://localhost:8082/signup.html`.

## Emails

When `APP_ENV` is `local`, emails are **not sent**. They are saved in
`mail_outbox.log` in the project root. To confirm a new account, sign up, open
that file and open the verification link inside it.

On the server (`APP_ENV` = `production`), fill the `MAIL_*` settings with the
SMTP data of a mail provider.

## Test accounts

You can sign up on the sign-up page with any email while `APP_ENV` is `local`.
The demo accounts from step 4 are another option.
To skip the email step, you can also create a verified user in phpMyAdmin:

1. Make a password hash (use your own password):

   ```
   C:\xampp\php\php.exe -r "echo password_hash('YOUR_PASSWORD', PASSWORD_DEFAULT);"
   ```

2. Run this SQL, with your email and the hash:

   ```sql
   INSERT IGNORE INTO communities (domain, created_at) VALUES ('myuni.edu', UTC_TIMESTAMP());

   INSERT INTO users (email, password_hash, community_id, email_verified_at, created_at)
   VALUES ('you@myuni.edu', 'PASTE_HASH_HERE',
           (SELECT id FROM communities WHERE domain = 'myuni.edu'),
           UTC_TIMESTAMP(), UTC_TIMESTAMP());
   ```

To test matching you need **two users with the same email domain**, a complete
profile with a photo for both, and at least 3 YES swipes on the same movies.
Use two browsers (or one normal and one private window). The minimum number of
shared movies is in the `settings` table (`min_shared_movies`).

## Login

The login lasts 14 days on the same device, so people stay logged in when they
close the installed app. Use "Log out" on a shared computer.

## Install the app (PWA)

- **Android (Chrome):** open the site, menu, "Install app" (or "Add to Home screen").
- **iPhone (Safari):** open the site, Share button, "Add to Home Screen".
- **Computer (Chrome or Edge):** click the install icon in the address bar.

The app can be installed only on `https://` sites (or `localhost`). The service
worker (`public_html/sw.js`) works like this:

- Pages, CSS and JS: it asks the internet first, so a new deploy shows right
  away. The saved copy is used only when there is no internet.
- Icons and the manifest: it shows the saved file and updates it in the background.
- It never saves the API, profile photos or PHP pages.

If you ever see an old file while you develop, open Chrome DevTools, Application,
Service Workers, and tick **Update on reload**. Ctrl+Shift+R also loads everything new.
If you change `sw.js` in a way that must throw away the saved files, change the
number in `CACHE_NAME`.

## Put it on the server

- Production is deployed with GitHub Actions (see the `.github` folder).
- Create `config/config.php` on the server with `APP_ENV` = `production`, the
  real database, and the `MAIL_*` data. It is never deployed from git.
- Create the database and run the SQL files in the same order as above.
- Add the movies (sample file or the import script).
- Make sure `public_html/uploads/photos/` exists and can be written by the server.
- Use HTTPS, or the app cannot be installed.

## Common problems

| Problem | What to check |
|---|---|
| `Missing config/config.php` | Copy `config.sample.php` to `config.php`. |
| 404 on `/signup.html` or `/api/...` | Apache `DocumentRoot` must be the `public_html` folder. |
| Welcome page of XAMPP appears | Same as above: restart Apache after changing `httpd.conf`. |
| "Server error" in the app | Read Apache's `error.log` (XAMPP Control Panel, Logs). |
| `Unknown column` or `Table doesn't exist` | A SQL file from step 3 was skipped. |
| No verification email | In `local` mode open `mail_outbox.log`. |
| The swipe screen has no movies | Run step 4 (sample movies or import). |
| No matches appear | Same community, complete profiles with photo, 3 shared YES swipes, preferences that fit both ways. |
| Photo upload fails | The `uploads/photos` folder must exist and be writable. |
| App icons do not load on your computer | They must be in `public_html/pwa-icons/` (not `icons`, see the note above). |
| Old JavaScript after a change | Ctrl+Shift+R, or "Update on reload" in DevTools. |

## Documentation

The API contract (every URL, request and answer) is in `docs/API-Contract.md`.