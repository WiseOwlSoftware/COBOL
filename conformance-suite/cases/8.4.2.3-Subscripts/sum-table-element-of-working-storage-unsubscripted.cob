*>--- conformance-case
*> id: sum-table-element-of-working-storage-unsubscripted
*> rules: [SR-8.4.2.3.3-5, 2014-SR-8.4.1.2.2-5]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: sum-table-element-of-working-storage-unsubscripted-control
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:8.4.2.3.3 SR5 (§2014:8.4.1.2.2 SR5): "Each table element reference shall be subscripted except when such
*> reference appears: ... g) As a data-name addend in the SUM clause of a report description entry."
*> The data-name addend is data-name-1, "the name of a numeric data item in the report section" (§2023:13.18.54.3 SR4).
*> WS-N is a table element of the working-storage section, so the addend is identifier-1, "a numeric data item not defined
*> in the report section" (SR5), which the exception does not name: it is subscripted.
*> A compiler that exempts every addend of the SUM clause accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMNOSU.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT ASSIGN TO "SUMNOSU.TXT".
DATA DIVISION.
FILE SECTION.
FD  RPT REPORT IS R1.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-N PIC 9 OCCURS 3 TIMES VALUE 1.
REPORT SECTION.
RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
01  TYPE DE LINE PLUS 1.
    03  COLUMN 1 PIC X(2) VALUE "D=".
01  TYPE CF FINAL LINE PLUS 1.
    03  COLUMN 1 PIC 9(5) SUM WS-N. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
