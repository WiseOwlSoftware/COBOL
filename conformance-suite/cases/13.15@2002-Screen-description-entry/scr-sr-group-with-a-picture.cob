*>--- conformance-case
*> id: scr-sr-group-with-a-picture
*> rules: [2002-SR-13.15.2-6, 2014-SR-13.17.2-6, SR-13.17.3-6, 2002-SR-13.16.38.2-1, 2014-SR-13.18.40.2-1,
*>    SR-13.18.40.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-group-with-a-picture-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR6: "The subject of the entry shall be an elementary screen item." A refusal: the entry SCR-G has
*> the PICTURE and FROM clauses, which only format 2 has, and an entry subordinate to it, so its subject is a group.
*> The PICTURE clause's own rule refuses the same entry (§2002:13.16.38.2 SR1, §2014:13.18.40.2 SR1, §2023:13.18.40.3
*> SR1: "The PICTURE clause may be specified only at the elementary level."), so a group with a PICTURE clause breaks
*> both; scr-sr-group-with-erase shows the first alone. Nothing else in the program is wrong. A compiler that accepts
*> it fails.
*> The later texts have the same rule: §2014:13.17.2 SR6, §2023:13.17.3 SR6.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX007.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-G PIC X(3) FROM WS-A. *> <<
        10  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
