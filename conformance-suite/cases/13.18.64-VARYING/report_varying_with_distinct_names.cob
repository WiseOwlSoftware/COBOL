*>--- conformance-case
*> id: report_varying_with_distinct_names
*> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2,
*>    2002-SR-13.16.62.2-2]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:13.18.64.3 SR2: "Data-name-1 shall not be defined
*> elsewhere in the source element, except as data-name-1 in
*> another VARYING clause of an entry not subordinate to the
*> subject of the current entry."
*> The control of pb1306-varying-name-reused-in-subordinate: the
*> same program with the violation removed (the subordinate entry
*> has a data-name of its own).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C172.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1306n1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  OCCURS 2 TIMES STEP 10 VARYING K FROM 1 BY 1.
                   04  COLUMN 1 PIC 9 OCCURS 2 TIMES STEP 3
                       VARYING J FROM 3 SOURCE J.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET-A.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
