*>--- conformance-case
*> id: scr-sr-using-line-counter
*> rules: [2002-SR-13.16.59.2-3, 2014-SR-13.18.61.2-3, SR-13.18.61.3-3,
*>    2002-SR-8.4.2.14.2-3, 2014-SR-8.4.2.15.2-3, SR-8.4.3.15.3-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-using-line-counter-control
*> requires: [A.4.2, A.4.11]
*> source-format: free
*>---
*> §2002:8.4.2.14.2 SR3: "LINE-COUNTER shall not be referenced as a receiving operand." and §2002:13.16.59.2 SR3:
*> "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage section." A refusal: the
*> USING clause names LINE-COUNTER, the line counter of the report RR, and its identifier sends the screen item its
*> value and receives it. Both rules refuse it: the counter is a receiving operand, and none of the four sections
*> defines it. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rules: §2014:8.4.2.15.2 SR3, §2014:13.18.61.2 SR3, §2023:8.4.3.15.3 SR3,
*> §2023:13.18.61.3 SR3. From 2014 the second one goes on to refuse a variable-length group, which the counter is not.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRLC5X.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SRLC5X.rpt".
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
    05  LINE 1 COLUMN 1 PIC 9(3) USING LINE-COUNTER. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
