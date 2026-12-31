# KRP.MK in the Omarchy bar

A button for [KRP.MK Radio & Intelligence](https://github.com/xxkrpmkxx/krp.mk). Click it for the latest from the towns you watch: police reports, news, warnings and traffic, with how much is new since you last looked.

![The card with two made-up towns](preview.png)

- **Left click** – the latest from up to six towns
- **Right click** – opens the app

## Install

The button needs the app:

```bash
git clone https://github.com/xxkrpmkxx/krp.mk
cd krp.mk && bin/install      # needs uv, and Node 24 with npm (or mise)
```

Then the button:

```bash
omarchy plugin add https://github.com/xxkrpmkxx/omarchy-krpmk.git --enable
```

## Remove

```bash
omarchy plugin remove io.github.xxkrpmkxx.krpmk
```

To take the app away as well, run `bin/uninstall` in its folder.

## What it does and doesn't do

It asks the app on your own computer (`127.0.0.1:47808`), and only when you open the card. It asks nothing on the internet, runs nothing in the background, and changes no settings. The app itself reads open sources on the internet; its README and SECURITY.md say which.

Headlines come from outside, so they are cut short and shown as plain text.

## Needs

Omarchy with its shell, `curl`, and the KRP.MK app. English and Swedish.

## Test

```bash
node tests/towns.test.mjs
```

## Licence

MIT. The app is AGPL-3.0.
