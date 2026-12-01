# MovieMatch API Contract

**Base URL:** https://moviematch.feippe.com

**Local testing:** http://localhost:8080 (with `APP_ENV = 'local'`). In local mode any email is accepted and emails are not sent. They are saved in a file called `mail_outbox.log` in the project folder.

## Contents

1. [General rules](#1-general-rules)
2. [Summary of the APIs](#2-summary-of-the-apis)
3. [Accounts](#3-accounts)
4. [Profile](#4-profile)
5. [Movies and swiping](#5-movies-and-swiping)
6. [Matches, accept and contact](#6-matches-accept-and-contact)
7. [Admin](#7-admin)
8. [Errors that can happen in any API](#8-errors-that-can-happen-in-any-api)
9. [Notes for the screens](#9-notes-for-the-screens)

---

## 1. General rules

- Each API has one method, GET or POST. Reading data uses GET and saving data uses POST. Any other method returns an error (405).
- The body of a POST request is JSON. Send the header `Content-Type: application/json`. The only exception is the photo upload, which is form data.
- A GET request has no body. When it needs a value, the value goes in the URL (for example `?match_id=12`).
- Every response is JSON and has a `success` field (`true` or `false`).
- When `success` is `false`, the response has a message in `error`. You can show that message to the user.
- After a successful login the server sets a session cookie. The browser sends it automatically in the next requests to the same site. You do not need to save anything in JavaScript.
- Emails are trimmed and converted to lowercase by the server.

## 2. Summary of the APIs

| Action | Method and URL | Needs login? |
|---|---|---|
| Sign up | POST /api/register.php | No |
| Login | POST /api/login.php | No |
| Logout | POST /api/logout.php | No |
| Ask for a password reset | POST /api/password-reset-request.php | No |
| Choose a new password | POST /api/password-reset.php | No |
| Get the logged in user | GET /api/me.php | Yes |
| Save the profile | POST /api/profile-save.php | Yes |
| Upload the profile photo | POST /api/photo-upload.php | Yes |
| Get the next movie | GET /api/movies-next.php | Yes |
| Swipe a movie (yes or no) | POST /api/swipe.php | Yes |
| List matches | GET /api/matches.php | Yes |
| Accept a match | POST /api/match-accept.php | Yes |
| Decline a match | POST /api/match-decline.php | Yes |
| See the contact of a match | GET /api/match-contact.php?match_id=12 | Yes |
| Read the minimum of shared movies | GET /api/admin-threshold.php | Admin |
| Change the minimum of shared movies | POST /api/admin-threshold-save.php | Admin |

---

## 3. Accounts

### Sign up

**POST /api/register.php**

Creates the account and sends an email with a link to confirm it. The user cannot log in until the email is confirmed. If the email cannot be sent, the account is not created and the user can try again.

Request:

```json
{ "email": "student@byupathway.edu", "password": "MyPassword123" }
```

Rules:

- The email must be valid.
- The password must have between 5 and 72 characters.
- In production the email must be a university email. Personal providers (Gmail, Outlook, Hotmail, Yahoo, iCloud and similar) are not accepted.
- The domain of the email defines the community. The first student from a domain creates it.

Responses:

| HTTP | When | Body |
|---|---|---|
| 201 | Account created | `{ "success": true, "message": "Check your email to confirm your account." }` |
| 400 | Invalid email | `{ "success": false, "error": "Please enter a valid email." }` |
| 400 | Password too short or too long | `{ "success": false, "error": "The password must have at least 5 characters." }` |
| 400 | Not a university email | `{ "success": false, "error": "Please use your university email." }` |
| 409 | Email already registered | `{ "success": false, "error": "This email is already registered." }` |
| 500 | The email could not be sent | `{ "success": false, "error": "We could not send the verification email. Please try again later." }` |

### Login

**POST /api/login.php**

Checks the email and password and starts the session. The email must be confirmed first. A blocked account can still log in, but every other API then answers 403 with `This account is blocked.` and closes the session.

Request:

```json
{ "email": "student@byupathway.edu", "password": "MyPassword123" }
```

Responses:

| HTTP | When | Body |
|---|---|---|
| 200 | Login OK. The session cookie is set. | `{ "success": true, "user": { "id": 1, "email": "student@byupathway.edu" } }` |
| 401 | Wrong email or password (the message is the same for both, on purpose) | `{ "success": false, "error": "Wrong email or password." }` |
| 403 | The email is not confirmed yet | `{ "success": false, "error": "Please confirm your email first." }` |

### Logout

**POST /api/logout.php**

Closes the session. It does not need a body (you can send an empty request or `{ }`).

| HTTP | When | Body |
|---|---|---|
| 200 | Session closed | `{ "success": true }` |

### Ask for a password reset

**POST /api/password-reset-request.php**

Sends an email with a link to choose a new password. The link is valid for 1 hour, and only the last link requested works. The answer is always the same, even if the email does not exist, so nobody can find out which emails are registered.

Request:

```json
{ "email": "student@byupathway.edu" }
```

| HTTP | When | Body |
|---|---|---|
| 200 | Always | `{ "success": true, "message": "If the email exists, we sent you a link." }` |

### Choose a new password

**POST /api/password-reset.php**

Changes the password using the token from the email link.

Request:

```json
{ "token": "abc123", "password": "MyNewPassword456" }
```

| HTTP | When | Body |
|---|---|---|
| 200 | Password changed | `{ "success": true, "message": "Your password was changed." }` |
| 400 | Password too short or too long | `{ "success": false, "error": "The password must have at least 5 characters." }` |
| 400 | The token is wrong, expired or already used | `{ "success": false, "error": "The link is not valid or it expired." }` |

### Links in the emails

These two links arrive by email. The frontend only needs to build the pages that receive the user.

**Confirm the email: GET /verify.php?token=...**

The link is valid for 24 hours. The server confirms the account and sends the user to the login page with the result in the URL:

| Redirect to | Meaning |
|---|---|
| /login.html?verified=1 | The email was confirmed. Show a message like "Your email is confirmed. You can log in now." |
| /login.html?verified=0 | The link is not valid or it expired. Show an error message. |

**Reset the password: GET /reset-password.html?token=...**

The link is valid for 1 hour. The page `reset-password.html` must read the token from the URL and send it, with the new password, to `/api/password-reset.php`.

Pages that must exist in `public_html`: `login.html` and `reset-password.html`.

---

## 4. Profile

### Get the logged in user

**GET /api/me.php** (no body, the user is known from the login session)

Success:

```json
{
  "success": true,
  "user": {
    "id": 1,
    "email": "student@byupathway.edu",
    "role": "user",
    "community": "byupathway.edu",
    "profile_complete": true,
    "profile": {
      "name": "Juve",
      "birth_date": "2000-05-20",
      "age": 26,
      "sex": "male",
      "photo_path": "/uploads/photos/9f2c1e.jpg",
      "match_mode": "one_to_one",
      "match_with": "any"
    }
  }
}
```

`role` is `"user"` or `"admin"`. If the user has not saved the profile yet, `profile` is `null` and `profile_complete` is `false`:

```json
{
  "success": true,
  "user": {
    "id": 1,
    "email": "student@byupathway.edu",
    "role": "user",
    "community": "byupathway.edu",
    "profile_complete": false,
    "profile": null
  }
}
```

Errors: see [section 8](#8-errors-that-can-happen-in-any-api) (not logged in, blocked account).

### Save the profile

**POST /api/profile-save.php**

Request:

```json
{ "name": "Juve", "birth_date": "2000-05-20", "sex": "male", "match_with": "any" }
```

- `sex` is `"female"` or `"male"`.
- `match_with` is `"female"`, `"male"` or `"any"`.
- `birth_date` is `YYYY-MM-DD`. The user must be at least 18. The date of birth is only used to calculate the age, and other users never see it.
- After saving, the server looks for new matches for this user.

Success:

```json
{ "success": true, "message": "Profile saved." }
```

Errors (HTTP 400):

```json
{ "success": false, "error": "Please enter your name." }
{ "success": false, "error": "Your name must have 60 characters or less." }
{ "success": false, "error": "Please enter your date of birth." }
{ "success": false, "error": "Please enter a valid date of birth." }
{ "success": false, "error": "Your date of birth cannot be in the future." }
{ "success": false, "error": "You must be at least 18 years old to use MovieMatch." }
{ "success": false, "error": "Please check your date of birth." }
{ "success": false, "error": "Please choose your sex." }
{ "success": false, "error": "Please choose who you want to match with." }
```

### Upload the profile photo

**POST /api/photo-upload.php**

This one is not JSON. It is sent as form data, with one file field named `photo`.

```
photo = (the image file)
```

The file must be JPG, PNG or WEBP, up to 5 MB. The profile must be saved first. A new photo replaces the old one. After saving, the server looks for new matches for this user.

Success:

```json
{ "success": true, "photo_path": "/uploads/photos/9f2c1e.jpg" }
```

Errors:

| HTTP | Body |
|---|---|
| 400 | `{ "success": false, "error": "Please choose a photo." }` |
| 400 | `{ "success": false, "error": "The photo is too big. The maximum is 5 MB." }` |
| 400 | `{ "success": false, "error": "The upload failed. Please try again." }` |
| 400 | `{ "success": false, "error": "The file is not an image." }` |
| 400 | `{ "success": false, "error": "Please use a JPG, PNG or WEBP photo." }` |
| 400 | `{ "success": false, "error": "Please save your profile first." }` |
| 500 | `{ "success": false, "error": "We could not save the photo. Please try again later." }` |

---

## 5. Movies and swiping

The movies come from our own catalog, which is loaded from TMDB. Everybody sees the movies in the same order (the most popular first), and a user never sees the same movie twice. A YES only shows taste. It does not mean the user wants to see that movie.

### Get the next movie

**GET /api/movies-next.php** (no body)

Returns the next movie the user has not swiped yet.

Success:

```json
{
  "success": true,
  "movie": {
    "id": 1,
    "tmdb_id": 27205,
    "title": "Inception",
    "overview": "Cobb, a skilled thief who ...",
    "poster_path": "/ljsZTbVsrQSqZgWeep2B1QiDKuh.jpg",
    "release_date": "2010-07-15",
    "poster_url": "https://image.tmdb.org/t/p/w500/ljsZTbVsrQSqZgWeep2B1QiDKuh.jpg"
  }
}
```

`poster_url` is ready to be used in `img.src`. It is `null` if the movie has no poster. `id` is the number to send to the swipe API.

When the user has swiped every movie (HTTP 404):

```json
{ "success": false, "error": "There are no more movies available. Please check back later." }
```

The movie data and posters are provided by TMDB. The app must show the TMDB credit.

### Swipe a movie

**POST /api/swipe.php**

Request:

```json
{ "movie_id": 1, "decision": "yes" }
```

`decision` is `"yes"` or `"no"`. If the user already swiped that movie, the new decision replaces the old one. After a `yes`, the server looks for new matches for this user.

Success:

```json
{ "success": true, "message": "Your swipe has been saved.", "decision": "yes" }
```

Errors:

| HTTP | Body |
|---|---|
| 400 | `{ "success": false, "error": "A valid movie ID is required." }` |
| 400 | `{ "success": false, "error": "Decision must be yes or no." }` |
| 404 | `{ "success": false, "error": "The selected movie does not exist." }` |

---

## 6. Matches, accept and contact

Two people have a match when they are in the same community, both have a confirmed email, a profile and a photo, their preferences fit each other (in both directions), and they said YES to at least the minimum number of the same movies (the default is 3, and an admin can change it, see [section 7](#7-admin)).

### List matches

**GET /api/matches.php** (no body)

Success:

```json
{
  "success": true,
  "matches": [
    {
      "id": 12,
      "name": "Ana",
      "age": 22,
      "sex": "female",
      "photo_path": "/uploads/photos/9f2c1e.jpg",
      "shared_movies": ["The Matrix", "Interstellar", "Inception"],
      "my_response": null,
      "both_accepted": false
    }
  ]
}
```

- `shared_movies` has the titles both people said YES to, the most popular first.
- `my_response` is `null` if the user has not answered yet, or `"accepted"` if the user already accepted.
- `both_accepted` is `true` only when both people accepted. Then the screen can show the "See contact" button.
- Matches that someone declined are not in the list. A match whose preferences no longer fit is also hidden, unless both people already accepted. Blocked users are not shown.

No matches yet:

```json
{ "success": true, "matches": [] }
```

### Accept a match

**POST /api/match-accept.php**

Request:

```json
{ "match_id": 12 }
```

Success, the other person has not answered yet:

```json
{ "success": true, "status": "waiting", "message": "Waiting for the other person to accept." }
```

Success, the other person already accepted:

```json
{ "success": true, "status": "accepted", "message": "It's a match! You can now see their contact." }
```

Errors:

| HTTP | Body |
|---|---|
| 400 | `{ "success": false, "error": "A valid match ID is required." }` |
| 404 | `{ "success": false, "error": "Match not found." }` |
| 409 | `{ "success": false, "error": "This match is no longer available." }` |
| 409 | `{ "success": false, "error": "You already answered this match." }` |

### Decline a match

**POST /api/match-decline.php**

Request:

```json
{ "match_id": 12 }
```

Success:

```json
{ "success": true, "message": "Match declined." }
```

When someone declines, the match disappears for both people and does not come back.

Errors: the same as accepting a match.

### See contact

**GET /api/match-contact.php?match_id=12** (no body)

Works only when both people accepted.

Success:

```json
{ "success": true, "contact": { "name": "Ana", "email": "ana@byupathway.edu" } }
```

Errors:

| HTTP | Body |
|---|---|
| 400 | `{ "success": false, "error": "A valid match ID is required." }` |
| 404 | `{ "success": false, "error": "Match not found." }` |
| 409 | `{ "success": false, "error": "This match is no longer available." }` |
| 403 | `{ "success": false, "error": "Both of you must accept first." }` |

---

## 7. Admin

These APIs are only for users with `role` = `"admin"` (the role is in the answer of `/api/me.php`). Any other user gets error 403 with the message `Not allowed.`

### Read the minimum of shared movies

**GET /api/admin-threshold.php** (no body)

Success:

```json
{ "success": true, "min_shared_movies": 3 }
```

### Change the minimum of shared movies

**POST /api/admin-threshold-save.php**

Request:

```json
{ "min_shared_movies": 4 }
```

The value must be a whole number from 1 to 50 (a text, a decimal or 0 are rejected). After saving, the server looks for new matches. If the number is lowered, new matches can appear right away. If it is raised, the matches that already exist are not removed.

Success:

```json
{ "success": true, "min_shared_movies": 4 }
```

Error (HTTP 400):

```json
{ "success": false, "error": "Enter a whole number between 1 and 50." }
```

---

## 8. Errors that can happen in any API

| HTTP | When | Body |
|---|---|---|
| 400 | The body of a POST is not valid JSON | `{ "success": false, "error": "Invalid request." }` |
| 401 | The user is not logged in (all the APIs that need login) | `{ "success": false, "error": "Please log in." }` |
| 403 | The account is blocked (the session is closed) | `{ "success": false, "error": "This account is blocked." }` |
| 403 | The user is not an admin (admin APIs) | `{ "success": false, "error": "Not allowed." }` |
| 405 | The method is not the one the API uses | `{ "success": false, "error": "Method not allowed." }` |
| 500 | Unexpected problem in the server | `{ "success": false, "error": "Server error. Please try again later." }` |

## 9. Notes for the screens

- The password must have at least 5 characters. Please check this in the form too, before calling the API.
- Always check `data.success` in the response, and show `data.error` to the user when it is false.
- Use relative URLs (for example `/api/login.php`). This way the same code works in local and in production, and the session cookie is sent automatically.
- If any API answers 401, send the user to the login page.
- The token of the reset link must be read from the URL (see the example below).
- Do not save the password anywhere in the browser (no localStorage, no cookies).
- The movie poster URL (`poster_url`) can be used directly in `img.src`.

**Example: calling the API with fetch**

```javascript
const response = await fetch('/api/login.php', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ email: email, password: password })
});

const data = await response.json();

if (data.success) {
  // login OK: data.user.id and data.user.email
} else {
  // show data.error to the user
}
```

**Example: reading data with GET**

```javascript
const response = await fetch('/api/matches.php');
const data = await response.json();

if (data.success) {
  // data.matches is the list
}
```

**Example: reading the token from the URL**

```javascript
const params = new URLSearchParams(window.location.search);
const token = params.get('token');
```
