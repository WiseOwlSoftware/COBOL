*>--- conformance-case
*> id: scr-sr-column-identifier-is-a-screen-item
*> rules: [2002-SR-13.16.14.2-12, 2014-SR-13.18.14.2-12, SR-13.18.14.3-12, 2002-GR-8.4.2.1-p1, 2014-GR-8.4.2.1-p1,
*>    GR-8.4.3.1.1-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the name in the COLUMN clause is declared in the screen section of the
*>    same source text"}
*> control: scr-sr-column-identifier-is-a-screen-item-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.14.2 SR12: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an elementary unsigned integer data item." A refusal: the identifier of the COLUMN clause is SCR-N, an
*> elementary unsigned integer that the screen section describes, a screen item. The name of a screen item is a
*> screen-name (§2002:13.15.2 SR1, §2014:13.17.2 SR1, §2023:13.17.3 SR1) and an identifier references a data item
*> (§2002:8.4.2.1, §2014:8.4.2.1, §2023:8.4.3.1.1), so a compiler may refuse the name without testing the section: no
*> program that names a screen item breaks one of the two alone; scr-sr-column-identifier-is-a-report-counter names a
*> data item. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.14.2 SR12, §2023:13.18.14.3 SR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX102.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(2) VALUE 5.
SCREEN SECTION.
01  SCR.
    05  SCR-N LINE 1 COLUMN 1 PIC 9(2) FROM WS-N.
    05  LINE 2 COLUMN SCR-N VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
