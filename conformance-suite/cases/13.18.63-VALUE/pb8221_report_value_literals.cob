*>--- conformance-case
*> id: pb8221_report_value_literals
*> rules: [2002-FMT-13.16.61.1, 2014-FMT-13.18.63.1, FMT-13.18.63.2]
*> accept: {from: 2002}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8221. The control of the refusals beside it: the report-section format of the VALUE clause with one literal and with
*> a list. A report group description entry has the report-section format of the VALUE clause, { VALUE IS | VALUES ARE } {
*> literal-1 } … and nothing more (§2002:13.13.1 and §2002:13.16.61.1 Format 4, §2014:13.15.1 and §2014:13.18.63.1 Format 4,
*> §2023:13.15.2 and §2023:13.18.63.2 Format 4). The columns are 1 for A; 3 and 5 for B and C, one literal for each; 7 and 9, both
*> D, the one literal of the clause; so the line is "A B C D D".
IDENTIFICATION DIVISION.
PROGRAM-ID. P8221J.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT-F ASSIGN TO "P8221J.TXT"
        ORGANIZATION IS SEQUENTIAL.
    SELECT IN-F ASSIGN TO "P8221J.TXT"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  PRT-F
    RECORD CONTAINS 20 CHARACTERS
    REPORT IS RPT-1.
FD  IN-F
    RECORD CONTAINS 20 CHARACTERS.
01  IN-R PIC X(20).
WORKING-STORAGE SECTION.
01  EOF PIC X VALUE "N".
REPORT SECTION.
RD  RPT-1.
01  DET-L TYPE IS DETAIL LINE NUMBER IS PLUS 1.
    02  COLUMN NUMBER IS 1 PIC X VALUE IS "A".
    02  COLUMN NUMBERS ARE 3 5 PIC X VALUES ARE "B" "C".
    02  COLUMN NUMBERS ARE 7 9 PIC X VALUE IS "D".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT-F
    INITIATE RPT-1
    GENERATE DET-L
    TERMINATE RPT-1
    CLOSE PRT-F
    OPEN INPUT IN-F
    READ IN-F AT END MOVE "Y" TO EOF END-READ
    IF EOF = "Y" DISPLAY "NO LINE" ELSE DISPLAY IN-R(1:9) END-IF
    CLOSE IN-F
    STOP RUN.
