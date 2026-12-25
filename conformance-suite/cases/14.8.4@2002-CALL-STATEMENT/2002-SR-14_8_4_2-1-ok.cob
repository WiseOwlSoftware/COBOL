      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-1-ok
      *> rules: [2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1, SR-14.9.4.3-1,
      *>    1985-SR-X.5.2.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_8_4_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM  PIC 9(8) VALUE 12345678.
       01 WS-NAME PIC X(8) VALUE "SUBPROGX".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL WS-NAME
               ON EXCEPTION DISPLAY "NOT FOUND"
           END-CALL
           STOP RUN.
       END PROGRAM MAINPROG-C.
