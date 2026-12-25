      *>--- conformance-case
      *> id: pb7730-external-record-name-in-two-programs
      *> rules: [2002-SR-8.4.1.1-p3, 2014-SR-8.4.1-p3,
      *>    SR-8.4.2.1-p3]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the R of
      *>    the external file F and the external record R of the other
      *>    program have one name"}
      *> control:
      *>    pb7730-external-record-name-in-two-programs-control
      *> source-format: fixed
      *>---
      *> kb/Work PB7730. §2002:8.4.1.1: "the same data-name shall not
      *> be used as the name of an external record and as the name of
      *> any other external data item described in the run unit";
      *> §2014:8.4.1 and §2023:8.4.2.1 say the same of "the same name".
      *> Each program's R is another external record, so a program that
      *> reads the name as the shared record reaches other storage: the
      *> first DISPLAY would show FFFF after the second program moved
      *> WWWW to R. At COBOL-85 the rule reaches only programs that
      *> contain one another
      *> (pb7730-external-record-name-in-two-programs-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730ef.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
<<     01 R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "FFFF" TO R.
           CALL "PB7730EB".
           DISPLAY R.
           CLOSE F.
           STOP RUN.
       END PROGRAM PB7730E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730EB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 R PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           MOVE "WWWW" TO R.
           EXIT PROGRAM.
       END PROGRAM PB7730EB.
