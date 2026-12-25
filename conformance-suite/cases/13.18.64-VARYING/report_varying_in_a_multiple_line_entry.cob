      *>--- conformance-case
      *> id: report_varying_in_a_multiple_line_entry
      *> rules: [SR-13.18.64.3-1, 2014-SR-13.18.64.2-1,
      *>    2002-SR-13.16.62.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR1: "The entry containing the VARYING clause
      *> shall also contain an OCCURS clause or, if the VARYING clause
      *> appears in a report group description entry, a multiple LINE or
      *> multiple COLUMN clause."
      *> The second entry of the report group D-1 has the VARYING clause
      *> and a multiple LINE clause (three line numbers), no OCCURS and
      *> no multiple COLUMN clause: it is accepted. Its three lines are
      *> presented on lines 9, 11 and 14, so LINE-COUNTER is 14 after the
      *> GENERATE statement.
      *> Fails if a multiple LINE clause does not count as a repetition
      *> of the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DVML.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "s7dvml.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  LN-E PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT 35 LINES.
       01  D-1 TYPE DE.
           03  LINE NUMBERS ARE 9 11 14 COLUMN 1 PIC 9
               VARYING V FROM 2 BY 3 SOURCE V.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE D-1.
           MOVE LINE-COUNTER TO LN-E.
           DISPLAY "LAST LINE " LN-E.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
