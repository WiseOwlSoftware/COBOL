*>--- conformance-case
*> id: pb556-value-when-set-false-at-non-88-ok
*> rules: [SR-13.18.63.3-33, 2014-SR-13.18.63.2-28,
*>    2002-SR-13.16.61.2-25]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb556-value-when-set-false-at-non-88: the same
      *> program without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C2956D2CF0.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE"
    STOP RUN.
