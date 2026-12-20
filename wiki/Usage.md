# Usage

Lower large, fridge-cold eggs into boiling water and keep a gentle boil. Run `egg-timer-ruby soft` (**6 min**), `egg-timer-ruby medium` (**8 min**) or `egg-timer-ruby hard` (**11 min**).

Press **p** to pause/resume, **r** to restart, **Space/Enter** to acknowledge and **q** to quit. When cooking finishes, transfer the eggs to ice water and press **c** for the separate **2 min ice bath**. If stdin is redirected, the process reports completion, rings once and exits; run `egg-timer-ruby cool` when ready for the bath.

`--plain` changes rendering to separate lines; `--no-bell` disables the terminal bell. The timer does not detach or save progress between runs, and your terminal may mute the bell.
