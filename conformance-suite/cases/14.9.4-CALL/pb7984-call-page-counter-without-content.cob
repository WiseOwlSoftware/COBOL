      *>--- conformance-case
      *> id: pb7984-call-page-counter-without-content
      *> rules: [SR-14.9.4.3-20, 2002-SR-14.8.4.2-17,
      *>    2014-SR-14.9.4.2-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7984-call-page-counter-without-content-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7984. PAGE-COUNTER is permitted as a receiving
      *> operand and no section of SR3 defines it, so the argument
      *> without a phrase would be BY CONTENT by GR9a2, and "BY CONTENT
      *> shall not be omitted when identifier-4 is an identifier that
      *> is permitted as a receiving operand" (§2002:14.8.4.2 SR17,
      *> §2014:14.9.4.2 SR20, §2023:14.9.4.3 SR20). Expected:
      *> COBOL9511. With the phrase written it is legal (the control).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7984b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT R1.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD R1 CONTROL FINAL PAGE LIMIT 10 HEADING 1 FIRST DETAIL 2.
       01 D1 TYPE DE LINE PLUS 1.
          05 COLUMN 1 PIC 999 SOURCE N.
       01 F1 TYPE CF FINAL LINE PLUS 1.
          05 S1 COLUMN 1 PIC 9(4) SUM N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           INITIATE R1.
           GENERATE D1.
           GENERATE D1.
<<         CALL "PB7984BS" AS NESTED USING PAGE-COUNTER.
           TERMINATE R1.
           CLOSE F.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984BS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
           IF L = 1 DISPLAY "PAGE 1" END-IF.
           MOVE 9 TO L.
           GOBACK.
       END PROGRAM PB7984BS.
       END PROGRAM PB7984B.
