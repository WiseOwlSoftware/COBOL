*>--- conformance-case
*> id: fmt_14_9_45_2_suppress_without_printing
*> rules: [FMT-14.9.45.2, 2002-FMT-14.8.41.1]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*> portable: unverified
*>---
      *> 2023:14.9.45.2 (2014:14.9.41.1; 2002:14.8.41.1): SUPPRESS PRINTING, where PRINTING is an optional word. The detail with N = 2 is
      *> not printed and LINE-COUNTER does not move for it (2023:14.9.45.4 GR3 d).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMT14945.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "FMT14945.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD FA REPORT IS RA.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 L PIC 9.
       REPORT SECTION.
       RD RA PAGE LIMIT 9 LINES.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE BEFORE REPORTING DA.
       S1-P.
           IF N = 2 SUPPRESS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FA
           INITIATE RA
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 3
               GENERATE DA
               MOVE LINE-COUNTER TO L
               DISPLAY L
           END-PERFORM
           TERMINATE RA
           CLOSE FA
           STOP RUN.
