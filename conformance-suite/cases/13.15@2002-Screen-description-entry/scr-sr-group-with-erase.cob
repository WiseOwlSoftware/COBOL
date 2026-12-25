*>--- conformance-case
*> id: scr-sr-group-with-erase
*> rules: [2002-SR-13.15.2-6, 2014-SR-13.17.2-6, SR-13.17.3-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-group-with-erase-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR6: "The subject of the entry shall be an elementary screen item." A refusal: the entry SCR-G has
*> the ERASE clause, which only format 2 has, and an entry subordinate to it, so its subject is a group. Nothing else
*> in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR6, §2023:13.17.3 SR6.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX008.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  SCR-G ERASE EOL. *> <<
        10  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
