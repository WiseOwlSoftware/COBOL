*>--- conformance-case
*> id: scr-sr-global-below-level-1
*> rules: [2002-SR-13.15.2-2, 2014-SR-13.17.2-2, SR-13.17.3-2, 2002-SR-13.16.25.2-1, 2014-SR-13.18.27.2-1,
*>    SR-13.18.27.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-global-below-level-1-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR2: "If the GLOBAL clause is specified, the screen-name format of the entry-name clause shall be
*> specified and level-number shall be 1." A refusal: the entry with the GLOBAL clause has a screen-name and
*> level-number 5. The GLOBAL clause's own rule says the same of a screen description entry (§2002:13.16.25.2 SR1 c,
*> §2014:13.18.27.2 SR1 c, §2023:13.18.27.3 SR1 c), so no program breaks one of the two alone. Nothing else in the
*> program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR2, §2023:13.17.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX005.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  SCR-A GLOBAL LINE 1 COLUMN 1 VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
