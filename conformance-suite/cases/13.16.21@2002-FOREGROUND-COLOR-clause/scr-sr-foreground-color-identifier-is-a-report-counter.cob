*>--- conformance-case
*> id: scr-sr-foreground-color-identifier-is-a-report-counter
*> rules: [2002-SR-13.16.21.2-1, 2014-SR-13.18.23.2-1, SR-13.18.23.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-foreground-color-identifier-is-a-report-counter-control
*> requires: [A.4.2, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.21.2 SR1: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an unsigned integer data item." A refusal: the identifier of the FOREGROUND-COLOR clause is
*> PAGE-COUNTER, the page counter of the report RR: an unsigned integer data item (§2002:8.4.2.14.3 GR1,
*> §2014:8.4.2.15.3 GR1, §2023:8.4.3.15.4 GR1) that none of the four sections describes. The report counter's own rule
*> (§2002:8.4.2.14.2 SR1, §2014:8.4.2.15.2 SR1, §2023:8.4.3.15.3 SR1) speaks of the report section and of the
*> procedure division only, so this rule alone refuses the program. Nothing else in the program is wrong. A compiler
*> that accepts it fails.
*> The later texts have the same rule: §2014:13.18.23.2 SR1, §2023:13.18.23.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX116.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SRX116.rpt".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS RR.
WORKING-STORAGE SECTION.
01  WS-A PIC 9(3) VALUE 1.
REPORT SECTION.
RD  RR PAGE LIMIT IS 60 LINES.
01  DET TYPE DETAIL LINE PLUS 1.
    05  COLUMN 1 PIC 9(3) SOURCE WS-A.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A" FOREGROUND-COLOR IS PAGE-COUNTER. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
