      *>--- conformance-case
      *> id: pb7867_report_named_twice_in_one_clause
      *> rules: [SR-13.18.46.3-2, SR-13.14.3-1, GR-13.18.46.4-1,
      *>     2002-SR-13.16.44.2-2, 1985-SR-XIII.3.3.3-2,
      *>    2014-SR-13.18.46.2-2]
      *> accept: {from: 85}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7867. "Each report-name-1 may appear in only one
      *> REPORT clause" (2002 13.16.44.2 SR2, 2014 13.18.46.2 SR2, 2023
      *> 13.18.46.3 SR2; 1985 XIII.3.3.3 SR2 "A report-name must appear
      *> in only one REPORT clause"). The rule counts clauses. The
      *> REPORTS clause of F names RPT twice, and it is the only clause
      *> that names it, so the program is legal and the file has the
      *> one report. Expected: the one GENERATE writes one line, so the
      *> character 7 stands once in the file. The refusal beside it,
      *> two clauses that name one report, is
      *> pb1285-report-in-two-clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7867.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7867.txt".
           SELECT CHK ASSIGN TO "pb7867.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORTS ARE RPT RPT.
       FD CHK.
       01 CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 7.
       01 SEVENS PIC 9 VALUE 0.
       01 AT-END-SW PIC X VALUE "N".
       REPORT SECTION.
       RD RPT.
       01 D TYPE DETAIL.
          05 LINE PLUS 1.
             10 COLUMN 1 PIC 9 SOURCE N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           INITIATE RPT.
           GENERATE D.
           TERMINATE RPT.
           CLOSE F.
           OPEN INPUT CHK.
           PERFORM READ-ONE UNTIL AT-END-SW = "Y".
           CLOSE CHK.
           DISPLAY SEVENS.
           STOP RUN.
       READ-ONE.
           READ CHK AT END MOVE "Y" TO AT-END-SW.
           IF AT-END-SW = "N" AND CHK-REC = "7"
               ADD 1 TO SEVENS.
