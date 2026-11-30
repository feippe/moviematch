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

## Install the app (PWA)

- **Android (Chrome):** open the site, menu, "Install app" (or "Add to Home screen").
- **iPhone (Safari):** open the site, Share button, "Add to Home Screen".
- **Computer (Chrome or Edge):** click the install icon in the address bar.

The app can be installed only on `https://` sites (or `localhost`). The service
worker (`public_html/sw.js`) saves CSS, JS and icons so the app opens fast. It
never saves the API, profile photos or PHP pages.

While you develop, the browser may show an old CSS or JS file for one reload.
In Chrome, open DevTools, Application, Service Workers, and tick **Update on
reload**. Ctrl+Shift+R also loads everything new.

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
| Old JavaScript after a change | Ctrl+Shift+R, or "Update on reload" in DevTools. |

## Documentation

The API contract (every URL, request and answer) is in the `docs` folder.




## Gabriel's Favorite Quote
> "I will go and do the things which the Lord hath commanded, for I know that the Lord giveth no commandments unto the children of men, save he shall prepare a way for them that they may accomplish the thing which he commandeth them."

-1 Nephi 3:7


## Abiodun's Favorite Quote
> "Commit to the LORDwhatever you do , and he will establish your plans"

-Proverbs 16:3

## Juvenson's Favorite Quote
> “For I know the plans I have for you,” declares the Lord, “plans to prosper you and not to harm you, plans to give you hope and a future.” 

-Jeremiah 29:11
