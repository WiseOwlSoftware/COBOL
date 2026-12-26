*>--- conformance-case
*> id: scr-sr-set-bell-twice
*> rules: [2002-SR-14.8.35.2-15, 2014-SR-14.9.35.2-15, SR-14.9.39.3-15]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-set-bell-twice-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.35.2 SR15: "Any particular screen-attribute shall not be specified more than once in a SET statement."
*> A refusal: the SET statement specifies BELL twice, each time with a setting of its own. Nothing else in the
*> program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.35.2 SR15, §2023:14.9.39.3 SR15.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX066.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    SET SCR-F ATTRIBUTE BELL ON BELL OFF *> <<
    DISPLAY "ACCEPTED"
    STOP RUN.
