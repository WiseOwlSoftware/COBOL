## PB6806 filed: the quota estimate ran 14 points high and stopped account 2's last hours of the week

`budget.py` put account 2 at 96.9 % of a 97 % line. It anchored on a status-line reading of 83 % that was 10 hours old,
then added its telemetry spend on top. The owner's meter showed 17 % of the week still unspent at the 2026-12-05 09:00
reset. The operator stopped starting work about an hour early, and that quota was lost. Filed as kb/Work PB6806, with
the two causes: an over-counting telemetry term, and the owner's stated readings never recorded as anchors. It also
gives the fix.
