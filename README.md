# TimePod

> Privacy-First Time Manager from Togaware

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)

[![GitHub](https://img.shields.io/badge/GitHub-Repository-blue?logo=github)](https://github.com/gjwgit/timepod)
[![GitHub License](https://img.shields.io/github/license/gjwgit/timepod)](https://raw.githubusercontent.com/gjwgit/timepod/dev/LICENSE)
[![Last Updated](https://img.shields.io/github/last-commit/gjwgit/timepod?label=last%20updated)](https://github.com/gjwgit/timepod/commits/dev/)
[![GitHub Issues](https://img.shields.io/github/issues/gjwgit/timepod)](https://github.com/gjwgit/timepod/issues)

Your data. Your privacy. Your choice to share.

[TimePod](https://gjwgit.github.io/timepod/) shows a large clock,
analog, digital or both, with the weekday and date. Tap
**Fullscreen** to fill the screen with the clock and keep the screen
awake. Leave it running on a spare phone, tablet or monitor as a
bedside or desk clock. The fullscreen clock drifts a little every
minute so an OLED screen does not burn in. Under **Settings** choose
what the clock shows: the analog face, the digits, the date, the
seconds, and 24 or 12 hour time. Under **Timers** run as many
countdown timers as you like, side by side in a grid, each ringing as
it runs out with a gentle fingerpicked guitar or a classical guitar
piece, each swelling over 15 seconds, or with beeps, as chosen under
**Settings**. The screen stays awake while a timer runs. Double tap a
timer's time to start it and have it fill the page, back to the grid
once it stops. Under **World** add cities from a searchable list of
time zones to see the time and date in each, its zone and offset from
UTC, and how far it is ahead of or behind local time. Under **Rave**
TimePod reminds you to take breaks from the computer, in the manner of
[Workrave](https://workrave.org): a short micro-break every few
minutes, a longer rest break, and a daily limit. Each break suggests an
exercise, with a picture, chosen at random to suit it: easy eye, hand
and neck exercises at the desk for a micro-break, and stretches or a
walk for a rest break. Tap **Exercises** on the Rave page to see one at
any time, browse them all, and add exercises of your own, which come up
in the breaks you choose and, logged in, are kept on your Pod. On a
GNU/Linux desktop an icon of three rings in the top bar fills towards
the micro-break (outermost), the rest break and the daily limit
(innermost), with the time left until each in its menu.

The app needs no login and collects nothing about you. It fetches only
its public change log, to show whether a newer version is out. Logging
in to your own personal online data store (Pod) is optional. Once logged
in, your timers and World cities are kept private and encrypted on your
own Pod, so every device you log in from has the same ones. A timer
counts down only on the device where it is started, unless you tap the
cloud on the Timers page to share countdowns, when a timer started on
one device runs on them all. Pods are an innovation from the inventor of
the World Wide Web, Sir Tim Berners-Lee. For more information visit the
[Solid Project](https://solidproject.org). **You do not need a Solid Pod
to use this app.**

TimePod is based on [Fullscreen
Clock](https://github.com/schorschii/FsClock-Android) 2.2 by Georg
Sieber, an Android app that is also free software under the GNU
General Public License version 3.

The app is developed by [Togaware](https://togaware.com) utilising
 Claude Code using our [solidui](https://pub.dev/packages/solidui)
 template for the [Flutter](https://flutter.dev) framework for a cross
 platform deployment.

We make this project available for free so if you appreciate the app
then please show some ❤️ and tap on the star at
[GitHub](https://github.com/gjwgit/timepod) to support our work. See
the [AU Solid Community](https://solidcommunity.au) **showcase** for
our apps using the Solid ecosystem.

## Installation

See the [Install
Guide](https://gjwgit.github.io/timepod/INSTALL.html) for
installation instructions for any platform.

## Screens

Here we walk through TimePod on various platforms and use cases. Every
screen looks the same across the devices from phones, tablets,
desktops and in a browser. As with all
[solidui](https://solidcommunity.au/showcase) apps, the screen size is
remembered on restarting the app.

To try it without any installation visit [TimePod
Web](https://timepod.solidcommunity.au) in your browser.

![TimePod running in a browser](assets/screenshots/timepod_web_landscape.png)

### The Family Room Clock

![TimePod as a Family Room Clock](assets/screenshots/timepod_android_landscape_fullscreen.png)

The app can be installed on a retired Android phone and sit in the
family room as the family clock. We get into this mode with a tap of
the full screen icon in the top toolbar to display the clock over the
whole screen, while turning off the screen sleep mode. Tap in the
window to restore to the original app.

### The Desktop Clock

![TimePod as a Desktop Clock](assets/screenshots/timepod_linux_landscape_desktop.png)

The app can sit inconspicuously in a small window on your computer's
desktop. Dark mode and light mode are supported. Tap the full screen
icon in the top toolbar to display the clock over the whole screen,
while turning off the screen sleep mode. Tap the `ESC` key or click in
the window to restore to the original window. Outside fullscreen, in
the app window or the desktop clock, the screen sleeps as usual.

On a technical note we see here the standard
[solidui](https://pub.dev/packages/solidui) scaffold that houses the
TimePod app including the top toolbar and the bottom app buttons.

## Transparent Desktop Clock

![Transparent TimePod on the desktop](assets/screenshots/timepod_linux_transparent_desktop.png)

The desktop transparent mode allows the time to sit by itself on the desktop.

Under **Settings** choose whether the desktop clock opens the size of
the app window, and where on the screen it opens: where it was last
left, a corner or the centre. On a Wayland desktop TimePod runs through
XWayland, as conky does, since GNOME on Wayland will not let an app
place its own window.

## World Clock

![TimePod's World Clock](assets/screenshots/timepod_linux_world_clock.png)

The **World** page shows the local time and then the time in the
cities you choose, each with its time zone, its date, and how far it is
ahead of or behind local time. Tap + to add a city, drag a city by its
handle to reorder them, and swipe one right to remove it. Logged in to
a Solid Pod, your cities are kept encrypted on your Pod so every device
shows the same ones.

Tap **The Current Time** to choose a date and time, and every clock
stops at that moment, as when finding a time for a meeting across the
world. Tap a city's clock instead to choose the time there, such as 3pm
in New York. Clear the time chosen to go back to the current time.

## Rave

The **Rave** page helps prevent repetitive strain injury and eye strain
by reminding you to rest, in the manner of
[Workrave](https://workrave.org). It counts your time at the computer
and calls three kinds of break:

+ A **micro-break** of 30 seconds every 3 minutes, to look away from
  the screen and rest your hands.
+ A **rest break** of 10 minutes every 45 minutes, to stand up,
  stretch and walk around.
+ A **daily limit** after 4 hours at the computer, time to stop until
  tomorrow.

As a break comes due a soft chime sounds and a dialog shows over
whichever page is open, counting the break down while the keyboard and
mouse are left alone. Touch them and the count pauses, resuming once
they are left alone again. Postpone a break for a little more time at
the computer, or skip it. A break taken of your own accord, by stepping
away for its length, counts as taken without being called. Each break
on the page shows the time left until it is due, and a micro-break or
rest break can be taken early with **Take now**.

Under **Settings** choose how often each break comes and how long it
lasts. A switch on the Rave page turns the reminders off. The times
are kept on this device only, since your time at one computer is not
your time at another.

On a Linux GNOME desktop, on Wayland or X11, TimePod counts the time
the keyboard or mouse is in use anywhere on the desktop, as Workrave
does. Elsewhere, including the web, it counts all the time the app is
open.

## Roadmap

TimePod is built using the [SolidUI](https://solidcommunity.au)
framework. This framework utilises open standard Solid Servers to
store any data within your personal online datastore (Pods). At this
time (November 2026) the Pod functionality is not utilised no data is
collected by the app nor shared with anyone. I do plan to support Pods
eventually whre calendar events can be securely and privately stored
and shared, if you choose, with other TimePod users. Some of the
functionality below will depend on supporting Solid Pods.

+ Configurable font and colour.

+ Add support for alarms and a stopwatch.

+ Add a calendar function to record event dates and times. A popup
  will appear at that date/time with the correspending event
  details. The popup remains until dismissed.

+ Allow individual events to be share with other Pods. A family might
  all be running TimePod to have the reminders popup for everyone.

+ Access RoloPod data within the user's Pod to catch birthdays,
  wedding anniversaries, etc, and then popup a reminder in TimePod the
  day before.

+ As we add support for Solid Pods data can be optionally shared
  across devices and other users of your choosing using secure and
  private personal data stores on Solid Pods.
