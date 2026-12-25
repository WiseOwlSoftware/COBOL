*>--- conformance-case
*> id: report-varying-name-is-a-data-item
*> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2,
*>    2002-SR-13.16.62.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: report_varying_name_of_its_own
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:13.18.64.3 SR2: "Data-name-1 shall not be defined
*> elsewhere in the source element, except as data-name-1 in
*> another VARYING clause of an entry not subordinate to the
*> subject of the current entry."
*> Data-name-1 is also a data item of the working-storage
*> section.
IDENTIFICATION DIVISION.
PROGRAM-ID. C5V002.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT ASSIGN TO "c5v002.rpt".
DATA DIVISION.
FILE SECTION.
FD  RPT REPORT IS R1.
WORKING-STORAGE SECTION.
01  K PIC 9 VALUE 0.
REPORT SECTION.
RD  R1.
01  D1 TYPE DE.
    02  LINE PLUS 1.
        03  COLUMN 1 PIC 9 OCCURS 2 TIMES STEP 3
            VARYING K SOURCE K. *> <<
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
