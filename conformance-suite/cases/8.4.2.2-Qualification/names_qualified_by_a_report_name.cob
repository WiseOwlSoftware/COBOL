*>--- conformance-case
*> id: names_qualified_by_a_report_name
*> rules: [FMT-8.4.2.2.2, 2002-FMT-8.4.1.1.1, 2014-FMT-8.4.1.1.1, GR-8.3.2.2-p2,
*>    SR-14.9.16.3-1, 2014-SR-14.9.15.2-1, 2002-SR-14.8.15.2-1]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:8.4.2.2.2, §2014:8.4.1.1.1, §2002:8.4.1.1.1: a data-name with a report-name as its last qualifier (format 1), and
*> PAGE-COUNTER and LINE-COUNTER IN or OF report-name (format 8). The reports R1 and R2 have the same description, so the
*> report-name alone tells their names apart.
*>  DET            the detail group of a GENERATE statement: two for R1 and one for R2.
*>  TOT            the sum counter: AMT is 5 for the two details of R1 and 7 for the detail of R2, so 10 and 7.
*>  PAGE-COUNTER   1 for both after INITIATE (§2023:14.9.21.4); the program makes it 4 for R1 only.
*>  LINE-COUNTER   each detail is on the line after the one before, so the counter of R1 is one more than that of R2.
*> Fails if the report-name is refused as a qualifier or a reference is resolved to the other report.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24QRN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT P1 ASSIGN TO "s24qrn1.txt".
    SELECT P2 ASSIGN TO "s24qrn2.txt".
DATA DIVISION.
FILE SECTION.
FD P1 REPORT IS R1.
FD P2 REPORT IS R2.
WORKING-STORAGE SECTION.
01 AMT PIC 9(2).
01 E1 PIC Z9.
01 E2 PIC Z9.
REPORT SECTION.
RD R1 CONTROL IS FINAL PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 2 LAST DETAIL 20 FOOTING 25.
01 DET TYPE IS DETAIL LINE PLUS 1.
    05 COLUMN 1 PIC Z9 SOURCE IS AMT.
01 TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
    05 TOT COLUMN 1 PIC Z9 SUM AMT.
RD R2 CONTROL IS FINAL PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 2 LAST DETAIL 20 FOOTING 25.
01 DET TYPE IS DETAIL LINE PLUS 1.
    05 COLUMN 1 PIC Z9 SOURCE IS AMT.
01 TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
    05 TOT COLUMN 1 PIC Z9 SUM AMT.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT P1 P2
    INITIATE R1 R2
    MOVE 5 TO AMT
    GENERATE DET OF R1
    GENERATE DET IN R1
    MOVE 7 TO AMT
    GENERATE DET OF R2
    MOVE TOT OF R1 TO E1
    MOVE TOT IN R2 TO E2
    DISPLAY "SUM COUNTERS " E1 " " E2
    MOVE 4 TO PAGE-COUNTER OF R1
    MOVE PAGE-COUNTER IN R1 TO E1
    MOVE PAGE-COUNTER OF R2 TO E2
    DISPLAY "PAGE COUNTERS " E1 " " E2
    COMPUTE E1 = LINE-COUNTER OF R1 - LINE-COUNTER IN R2
    DISPLAY "LINES MORE IN R1 " E1
    TERMINATE R1 R2
    CLOSE P1 P2
    STOP RUN.
