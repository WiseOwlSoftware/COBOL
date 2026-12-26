*>--- conformance-case
*> id: scr-sr-occurs-dynamic
*> rules: [2014-SR-13.18.38.2-11, SR-13.18.38.3-11]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: scr-sr-occurs-dynamic-control
*> requires: [A.4.2, A.4.4]
*> source-format: free
*>---
*> §2014:13.18.38.2 SR11: "An OCCURS clause specified in a screen description entry shall be a format 1 OCCURS clause
*> without any optional phrases." A refusal: the OCCURS clause of the screen item is OCCURS DYNAMIC, format 4. The
*> entry has no VALUE, FROM, TO or USING clause, so no rule on the operand of a table is broken; the ERASE clause is
*> what an elementary screen item needs (§2014:13.17.2 SR7). Nothing else in the program is wrong. A compiler that
*> accepts it fails.
*> The later texts have the same rule: §2023:13.18.38.3 SR11.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX042.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 ERASE EOL OCCURS DYNAMIC TO 3. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
