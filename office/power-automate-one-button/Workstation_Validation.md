# v0.1.42 office workstation validation

On December 3, 2026, Glenn confirmed these results on the doctor’s office PC using fictional Eaglesoft records.

- Clicking Import from Eaglesoft launched the Referral One Button Pilot desktop flow and filled the referral form in Chrome.
- Clicking Import from Eaglesoft with patient details already in the form preserved the existing values and showed the overwrite guard.
- Switching to a different fictional record with no Cellular Phone updated the name and birth date and left Patient phone blank.

The v0.1.42 change replaced F8 with F13 to address a possible conflict with ScreenHunter. Before the workstation run, a simulated browser event check verified that F13 armed the paste receiver and F8 did not.

Glenn also confirmed a normal import after disabling the temporary Display message action. Recovery after switching away from Chrome during the handoff was checked in simulation.

## December 4, 2026

The v0.1.43 pilot successfully imported a fictional record on the doctor’s office PC. On December 3, an attempt had finished in Power Automate while the referral fields remained blank. The v0.1.43 status can distinguish a missing F13 signal from a missing paste. No failed run status has been captured with that diagnostic. Glenn then confirmed a second import succeeded in the same Chrome tab after using Clear referral, with Power Automate open in the background. In a deliberate closed Edit Patient test, Power Automate stopped at action 2, Get details of the UI element in window. Chrome reported a timeout before receiving F13. Glenn reopened the fictional Edit Patient window and confirmed the retry succeeded in the same Chrome tab.
