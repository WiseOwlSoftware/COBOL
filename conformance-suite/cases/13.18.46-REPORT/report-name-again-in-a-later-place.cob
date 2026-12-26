      *>--- conformance-case
      *> id: report-name-again-in-a-later-place
      *> rules: [SR-13.18.46.3-2, 2014-SR-13.18.46.2-2,
      *>    2002-SR-13.16.44.2-2, 1985-SR-XIII.3.3.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: report_names_each_in_one_clause
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.46.3 SR2 (§2014:13.18.46.2 SR2, §2002:13.16.44.2
      *> SR2): "Each report-name-1 may appear in only one REPORT
      *> clause." R1 is in the clause of P1 and is the second name in
      *> that of P2, after R2, which is in one clause only.
      *> Fails if only the first name of a REPORT clause is compared
      *> with the names of the other clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "reptwo1.prt".
           SELECT P2 ASSIGN TO "reptwo2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
<<     FD  P2 REPORTS ARE R2 R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       RD  R2.
       01  D2 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
