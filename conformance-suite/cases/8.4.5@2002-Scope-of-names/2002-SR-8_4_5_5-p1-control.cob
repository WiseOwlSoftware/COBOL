      *>--- conformance-case
      *> id: 2002-SR-8_4_5_5-p1-control
      *> rules: [2002-SR-8.4.5.5-p1, SR-8.4.6.6-p1, 2014-SR-8.4.5.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_5_5-p1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2.
           GOBACK.
       END FUNCTION DOUBLEIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLEIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       01 Y PIC 9(4) VALUE 3.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLEIT(Y) TO X.
           IF X = 6 DISPLAY "OK" END-IF.
           STOP RUN.
       END PROGRAM MAINP.
