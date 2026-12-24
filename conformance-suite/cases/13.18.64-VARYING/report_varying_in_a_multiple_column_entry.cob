*>--- conformance-case
*> id: report_varying_in_a_multiple_column_entry
*> rules: [SR-13.18.64.3-1, 2014-SR-13.18.64.2-1,
*>    2002-SR-13.16.62.2-1]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:13.18.64.3 SR1: "The entry containing the VARYING clause
*> shall also contain an OCCURS clause or, if the VARYING clause
*> appears in a report group description entry, a multiple LINE
*> or multiple COLUMN clause."
*> The control of report-varying-no-repetition: the same program
*> with the violation removed (the entry has a multiple COLUMN
*> clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C171.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rwvysr1-p10rp.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 D-1 TYPE DE.
          03 LINE PLUS 1.
             05 COLUMNS 1 3 PIC 9 SOURCE IS RV-A
                VARYING RV-A FROM 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE D-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
