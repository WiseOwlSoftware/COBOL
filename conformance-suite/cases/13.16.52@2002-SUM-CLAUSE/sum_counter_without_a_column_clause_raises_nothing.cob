      *>--- conformance-case
      *> id: sum_counter_without_a_column_clause_raises_nothing
      *> rules: [2002-GR-13.16.52.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.3 GR4: "If the entry also contains a COLUMN
      *> clause, the sum counter acts as a source data item", and "If
      *> the associated size error indicator is set, an
      *> EC-REPORT-SUM-SIZE exception condition is set to exist". GR3
      *> only sets that indicator when 6 + 6 passes the PIC 9 of the
      *> counter. S1 has no COLUMN clause, so R1 ends without the
      *> condition; S2 has one, and the condition exists when the
      *> control footing of R2 is presented, which shows that the
      *> check is on. A compiler that raises it for every counter of
      *> the group prints RAISED before R1 ENDED. From 2014 the
      *> addition itself raises it (§2014:13.18.54.3 GR3).
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M30SNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M30SNC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  B PIC 9 VALUE 6.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE B.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  S1 PIC 9 SUM B.
           05  COLUMN 5 PIC X VALUE "T".
       RD  R2 CONTROL IS FINAL.
       01  D2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE B.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  S2 COLUMN 1 PIC 9 SUM B.
           05  COLUMN 5 PIC X VALUE "T".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-SUM-SIZE.
       H-P.
           DISPLAY "RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           GENERATE D1
           TERMINATE R1
           DISPLAY "R1 ENDED"
           INITIATE R2
           GENERATE D2
           GENERATE D2
           TERMINATE R2
           DISPLAY "R2 ENDED"
           CLOSE PRT
           STOP RUN.
