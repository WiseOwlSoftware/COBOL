*>--- conformance-case
*> id: scr-sr-from-a-report-sum-counter
*> rules: [2002-SR-13.16.23.2-1, 2014-SR-13.18.25.2-1, SR-13.18.25.3-1, 2002-SR-13.7.5.1.3-1, 2014-SR-13.8.5.1.3-1,
*>    SR-13.8.6.2.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-from-a-report-sum-counter-control
*> requires: [A.4.2, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.23.2 SR1: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." A refusal: the FROM clause names RS-T, the sum counter of a report: a numeric data item (§2002:13.16.52.3
*> GR1, §2014:13.18.54.3 GR1, §2023:13.18.54.4 GR1) that the report section defines and that a MOVE statement may send
*> to the screen item. The report section's own rule refuses the same reference, a clause of another section that
*> refers to a report item (§2002:13.7.5.1.3, §2014:13.8.5.1.3, §2023:13.8.6.2.3), so no program that names a report
*> item breaks one of the two alone. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.25.2 SR1, §2023:13.18.25.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX105.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SRX105.rpt".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS RR.
WORKING-STORAGE SECTION.
01  WS-A PIC 9(3) VALUE 1.
REPORT SECTION.
RD  RR CONTROL IS FINAL PAGE LIMIT IS 60 LINES.
01  DET TYPE DETAIL LINE PLUS 1.
    05  COLUMN 1 PIC 9(3) SOURCE WS-A.
01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
    05  RS-T COLUMN 1 PIC 9(3) SUM WS-A.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) FROM RS-T. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
