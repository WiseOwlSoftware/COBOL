      *>--- conformance-case
      *> id: call-nested-returning-report-item
      *> rules: [2002-SR-14.8.4.2-7, 2014-SR-14.9.4.2-7,
      *>    SR-14.9.4.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: call-nested-returning-report-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR7 (§2014:14.9.4.2 SR7, §2002:14.8.4.2 SR7),
      *> under the heading of every format: identifier-3 references a
      *> data item of the file, working-storage, local-storage or
      *> linkage section (the communication section too at 2002). S1 on
      *> the marked line is a sum counter of the report section, in the
      *> format with AS. The control returns into working-storage.
      *> Fails if a compiler checks the section of identifier-3 only in
      *> a CALL without AS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NRR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P3NRR.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT R1.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 W PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD R1 CONTROL FINAL PAGE LIMIT 10 HEADING 1 FIRST DETAIL 2.
       01 D1 TYPE DE LINE PLUS 1.
          05 COLUMN 1 PIC 999 SOURCE N.
       01 F1 TYPE CF FINAL LINE PLUS 1.
          05 S1 COLUMN 1 PIC 9(4) SUM N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           INITIATE R1
<<         CALL "P3NRRS" AS NESTED RETURNING S1
           IF W = 42 DISPLAY "GOT 42" END-IF
           TERMINATE R1
           CLOSE F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NRRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       P1.
           MOVE 42 TO R
           GOBACK.
       END PROGRAM P3NRRS.
       END PROGRAM P3NRR.
