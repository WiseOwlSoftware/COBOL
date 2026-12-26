*>--- conformance-case
*> id: scr-sr-occurs-group-line-without-plus
*> rules: [2002-SR-13.16.36.2-14, 2014-SR-13.18.38.2-15, SR-13.18.38.3-15]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-occurs-group-line-without-plus-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.36.2 SR14: "If a screen description entry that includes the OCCURS clause also contains the LINE
*> clause, then the LINE clause shall include the PLUS or MINUS phrase, unless the screen description entry also
*> includes a COLUMN clause with a PLUS or MINUS phrase." A refusal: a group has OCCURS and LINE 5. The COLUMN clause
*> with PLUS is in the entry of the item under it, not in the entry that has the OCCURS clause, so the exception does
*> not apply. Nothing else in the program is wrong. A compiler that looks for PLUS anywhere in the group accepts it
*> and fails. The later texts have the same rule: §2014:13.18.38.2 SR15, §2023:13.18.38.3 SR15.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXOCGR.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 5 OCCURS 3 TIMES. *> <<
        10  COLUMN PLUS 1 VALUE "*".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
