      *>--- conformance-case
      *> id: user-function-as-a-receiving-operand-control
      *> rules: [SR-8.4.3.2.3-1, 2014-SR-8.4.2.2.2-1,
      *>    2002-SR-8.4.2.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of user-function-as-a-receiving-operand: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UFRECVF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
           ADD 1 TO A GIVING R.
           GOBACK.
       END FUNCTION UFRECVF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UFRECVC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UFRECVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 4.
       01 T PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION UFRECVF (N) TO T.
           IF T = 5 DISPLAY "FIVE" END-IF.
           STOP RUN.
       END PROGRAM UFRECVC.
