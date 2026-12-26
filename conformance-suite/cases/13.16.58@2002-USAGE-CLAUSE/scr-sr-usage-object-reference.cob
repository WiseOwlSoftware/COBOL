*>--- conformance-case
*> id: scr-sr-usage-object-reference
*> rules: [2002-SR-13.16.58.2-16, 2014-SR-13.18.60.2-17, SR-13.18.60.3-17]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-usage-object-reference-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.58.2 SR16: "In a screen description entry, only DISPLAY or NATIONAL may be specified." A refusal: an
*> elementary screen item has USAGE OBJECT REFERENCE. A data item of that usage has no PICTURE clause, and the entry
*> has none: its BELL clause is enough for an elementary screen item (§2002:13.15.2 SR7). Nothing else in the program
*> is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.60.2 SR17, §2023:13.18.60.3 SR17.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX051.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  BELL USAGE OBJECT REFERENCE. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
