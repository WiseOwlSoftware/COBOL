      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-linage
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-I-O-LINAGE. A page of 0 lines gives the WRITE status 90,
      *>   LINAGE-COUNTER is 0, and each later WRITE has status 90 until
      *>   the file is closed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63B7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "d14a63b7.dat" FILE STATUS IS SL.
       DATA DIVISION.
       FILE SECTION.
       FD L LINAGE IS PG LINES.
       01 LR PIC X(4).
       WORKING-STORAGE SECTION.
       01 SL PIC XX.
       01 PG PIC 99 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT L.
           MOVE "AAAA" TO LR.
           WRITE LR.
           DISPLAY SL " " LINAGE-COUNTER.
           MOVE 0 TO PG.
           WRITE LR AFTER ADVANCING PAGE.
           DISPLAY SL " " LINAGE-COUNTER.
           MOVE 3 TO PG.
           WRITE LR.
           DISPLAY SL " " LINAGE-COUNTER.
           CLOSE L.
           DISPLAY SL.
           STOP RUN.
