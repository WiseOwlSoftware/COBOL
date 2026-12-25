      *>--- conformance-case
      *> id: pb1250-function-formal-other-receivers-control
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1250-function-formal-arithmetic-receiver and
      *> pb1250-function-formal-refmod-receiver: both statements store
      *> into P-R, the returning item, which is no formal parameter.
      *> 12 + 1 = 13, and a 3 in the first position makes 3013.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1250CF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-X PIC 9(4).
       01  P-R PIC 9(4).
       PROCEDURE DIVISION USING P-X RETURNING P-R.
       P-MAIN.
           MOVE P-X TO P-R
           ADD 1 TO P-R
           MOVE "3" TO P-R (1:1)
           GOBACK.
       END FUNCTION PB1250CF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1250CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1250CF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(4) VALUE 12.
       01  B PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION PB1250CF(A) TO B
           DISPLAY B
           STOP RUN.
       END PROGRAM PB1250CM.
