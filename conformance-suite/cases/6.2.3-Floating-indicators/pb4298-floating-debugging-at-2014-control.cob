*>--- conformance-case
*> id: pb4298-floating-debugging-at-2014-control
*> rules: [2014-SR-6.2.2-p1, SR-6.2.3.1-p1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb4298-floating-debugging-at-2014: the line has the
*> floating comment indicator.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4298K14.
PROCEDURE DIVISION.
P1.
    DISPLAY "A".
*> DISPLAY "DEBUG".
    DISPLAY "B".
    STOP RUN.
