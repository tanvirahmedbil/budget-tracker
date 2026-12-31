# Developing Spent

Plain HTML, CSS and JavaScript, with no build step for the web app. Capacitor
wraps the same files as the Android app.

## Run locally

```sh
npx serve public
```

## Files

```
public/
  index.html             the four screens
  styles.css             all styling (light + dark mode)
  app.js                 all logic
  sw.js                  offline support + notifications
  manifest.webmanifest   install info
  fonts/                 Bricolage Grotesque (SIL OFL), self-hosted
  icons/                 app icons
assets/                  Android icon and splash sources
capacitor.config.json    Android wrapper config
netlify.toml             Netlify config
docs/                    this file and the README images
```

Entries are kept in the browser's local storage on the device.

## Release an update

1. Bump `VERSION` in `public/app.js` and `CACHE` in `public/sw.js`, so installed
   phones pick up the change.
2. Push to `main`. `.github/workflows/android.yml` builds and signs `Spent.apk` and
   publishes it as the latest release. Netlify redeploys the web app when its
   production branch (set in Netlify) is pushed.

A push that only touches documentation does not create a release.

## Deploy your own copy on Netlify

Import the repo with **Add new site**, then **Import an existing project**. Leave
the build command empty. `netlify.toml` sets the publish directory to `public`.

## Android signing

The release key is stored only in the `ANDROID_SIGNING_KEY` repository secret
(**Settings**, **Secrets and variables**, **Actions**) and in the owner's own
backup. `scripts/sign-apk.sh` signs the APK with it and refuses any other key.

If the secret is missing, the workflow still builds the app but publishes nothing.
If the key is lost, phones can no longer update: every user would have to uninstall
and restore from a backup.

Releases up to 1.2.1 used a public debug key, so they cannot be updated in place.
