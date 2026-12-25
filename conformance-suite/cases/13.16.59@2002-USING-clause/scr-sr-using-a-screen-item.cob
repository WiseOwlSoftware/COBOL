*>--- conformance-case
*> id: scr-sr-using-a-screen-item
*> rules: [2002-SR-13.16.59.2-3, 2014-SR-13.18.61.2-3, SR-13.18.61.3-3, 2002-GR-8.4.2.1-p1, 2014-GR-8.4.2.1-p1,
*>    GR-8.4.3.1.1-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the name in the USING clause is declared in the screen section of the
*>    same source text"}
*> control: scr-sr-using-a-screen-item-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.59.2 SR3: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." A refusal: the USING clause names SCR-A, a screen item, which the screen section defines and none of the
*> four. The name of a screen item is a screen-name (§2002:13.15.2 SR1, §2014:13.17.2 SR1, §2023:13.17.3 SR1) and an
*> identifier references a data item (§2002:8.4.2.1, §2014:8.4.2.1, §2023:8.4.3.1.1), so a compiler may refuse the
*> name without testing the section: no program that names a screen item breaks one of the two alone;
*> scr-sr-using-a-report-counter names a data item. Nothing else in the program is wrong. A compiler that accepts it
*> fails.
*> The later texts have the same rule: §2014:13.18.61.2 SR3, §2023:13.18.61.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX037.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-A LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) USING SCR-A. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
