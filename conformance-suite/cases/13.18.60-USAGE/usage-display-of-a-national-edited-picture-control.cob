      *>--- conformance-case
      *> id: usage-display-of-a-national-edited-picture-control
      *> rules: [2002-SR-13.16.58.2-19, 2014-SR-13.18.60.2-20,
      *>    SR-13.18.60.3-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of usage-display-of-a-national-edited-picture: the
      *> USAGE clause has the NATIONAL phrase. The / is inserted
      *> between the two pairs of characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310NEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC NN/NN USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"ABCD" TO X.
           IF X = N"AB/CD"
               DISPLAY "EDITED"
           ELSE
               DISPLAY "NOT EDITED"
           END-IF.
           STOP RUN.
