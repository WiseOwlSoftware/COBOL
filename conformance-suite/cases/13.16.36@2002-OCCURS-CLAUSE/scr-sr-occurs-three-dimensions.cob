*>--- conformance-case
*> id: scr-sr-occurs-three-dimensions
*> rules: [2002-SR-13.16.36.2-11, 2014-SR-13.18.38.2-12, SR-13.18.38.3-12]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-occurs-three-dimensions-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.36.2 SR11: "The maximum number of dimensions for a table described in a screen description entry is
*> two." A refusal: the last screen item lies in a table of three dimensions, one more than the maximum. Nothing else
*> in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.38.2 SR12, §2023:13.18.38.3 SR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX028.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  OCCURS 2 TIMES.
        10  OCCURS 2 TIMES.
            15  LINE PLUS 1 COLUMN PLUS 1 VALUE "B" OCCURS 2 TIMES. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
