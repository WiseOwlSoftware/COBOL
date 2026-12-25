      *>--- conformance-case
      *> id: 2002-SR-14_7_1-p1-2-ok
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1, SR-14.8.2.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_7_1-p1-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBP-C" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X OPTIONAL Y.
           DISPLAY X
           EXIT PROGRAM.
       END PROGRAM SUBP-C.
       END PROGRAM MAINP-C.
