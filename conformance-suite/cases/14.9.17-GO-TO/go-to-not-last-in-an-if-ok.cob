      *>--- conformance-case
      *> id: go-to-not-last-in-an-if-ok
      *> rules: [2002-SR-14.8.16.2-2, 2014-SR-14.9.16.2-2,
      *>    SR-14.9.17.3-2, 1985-SR-VI.6.15.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of go-to-not-last-in-an-if: GO TO is the last
      *> statement of the sequence in the IF statement. It is
      *> executed, so U is not displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTNLIF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "S".
           IF N = 1
               DISPLAY "T" GO TO PARA-A
           END-IF.
           DISPLAY "U".
       PARA-A.
           DISPLAY "A".
           STOP RUN.
