*>--- conformance-case
*> id: pb1474-source-expression-subscripted-by-page-counter
*> rules: [SR-8.4.2.3.3-8, 2014-SR-8.4.1.2.2-8, 2002-SR-8.4.1.2.2-8]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: report-section-subscript-of-a-data-item
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:8.4.2.3.3 SR8, §2014:8.4.1.2.2 SR8, §2002:8.4.1.2.2 SR8: "In the report section, neither a sum counter nor the
*> LINE-COUNTER and PAGE-COUNTER identifiers may be used as a subscript."
*> The marked SOURCE clause has an arithmetic expression, in which the identifier PAGE-COUNTER is the subscript of TE.
*> Fails if the counter is accepted there, as it is in the procedure division.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8R2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT ASSIGN TO "S23R8RC".
DATA DIVISION.
FILE SECTION.
FD RPT REPORT IS R1.
WORKING-STORAGE SECTION.
01 WK PIC 9 VALUE 1.
01 TB.
   05 TE PIC 9 OCCURS 9 VALUE 1.
REPORT SECTION.
RD R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
01 D1 TYPE IS DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC 99 SOURCE IS TE(WK).
   05 COLUMN 5 PIC 99 SOURCE IS TE(PAGE-COUNTER) + 1. *> <<
01 TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
   05 DSUM COLUMN 1 PIC 99 SUM WK.
   05 COLUMN 5 PIC 99 SUM TE(WK).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RPT.
    INITIATE R1.
    GENERATE D1.
    TERMINATE R1.
    CLOSE RPT.
    DISPLAY "DONE".
    STOP RUN.
