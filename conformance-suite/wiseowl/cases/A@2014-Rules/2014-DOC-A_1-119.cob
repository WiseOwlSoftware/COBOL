      *>--- conformance-case
      *> id: 2014-DOC-A_1-119
      *> rules: [2014-DOC-A.1-119]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.26.3 GR16: where the output medium stands after OPEN
      *> OUTPUT, with respect to physical page boundaries, is the
      *> implementor's. The determination (A.1 item 130 of 2023, shared by
      *> 2014-DOC-A.1-119): at the top of the first page, and the OPEN writes
      *> nothing.
      *> E, opened and closed, holds no record: an OPEN that advanced the
      *> medium would give it one. F's first WRITE AFTER ADVANCING PAGE goes
      *> to the next page, so its first character is a form feed (ordinal 13)
      *> and the record follows it: a medium not yet on a page would take the
      *> record first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A1119.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT E ASSIGN TO "d14a1119e.dat".
           SELECT F ASSIGN TO "d14a1119f.dat".
           SELECT F-RAW ASSIGN TO "d14a1119f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD E.
       01 E-REC PIC X.
       FD F.
       01 F-REC PIC X(3).
       FD F-RAW.
       01 RAW-REC PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT E.
           CLOSE E.
           OPEN INPUT E.
           READ E AT END DISPLAY "E EMPTY"
               NOT AT END DISPLAY "E HAS DATA".
           CLOSE E.
           OPEN OUTPUT F.
           WRITE F-REC FROM "AAA" AFTER ADVANCING PAGE.
           CLOSE F.
           OPEN INPUT F-RAW.
           READ F-RAW AT END DISPLAY "F EMPTY".
           IF FUNCTION ORD (RAW-REC) = 13 DISPLAY "FORM FEED"
               ELSE DISPLAY "FIRST " RAW-REC.
           READ F-RAW AT END DISPLAY "F SHORT".
           DISPLAY "THEN " RAW-REC.
           CLOSE F-RAW.
           STOP RUN.
