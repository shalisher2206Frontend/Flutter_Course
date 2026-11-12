# Practice 10

## Event order

Predicted:
A
C
fetchStudents #1
B
6 students

B and "6 students" appear about two seconds later.

Actual:
[Write your observed order here.]

Using sleep() blocks the event loop and delays the first frame.
Using await Future.delayed() lets the app continue working.

## Error experiments

Expected errors:

setState() called after dispose()

Unhandled Exception: Instance of 'NoConnectionException'

Unhandled Exception: Bad state: server rejected 6

Actual console lines:
[Paste the lines from your experiments here.]

The broken Save handler closes the screen before saving finishes.
The corrected handler closes it only after success.

## Countdown

With cancel():
[Write what happens after leaving version B.]

Without cancel():
[Write what happens after leaving version B.]

With StreamBuilder:
[Write what happens after leaving version A.]

Restore the mounted checks and cancel() after the experiments.

## Screenshots

- screenshot_error.png
- screenshot_countdown.png