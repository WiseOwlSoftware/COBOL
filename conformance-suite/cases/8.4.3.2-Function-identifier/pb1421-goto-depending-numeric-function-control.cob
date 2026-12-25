*>--- conformance-case
*> id: pb1421-goto-depending-numeric-function-control
*> rules: [SR-8.4.3.2.3-11, SR-14.9.17.3-1,
*>    2014-SR-8.4.2.2.2-11, 2014-SR-14.9.16.2-1,
*>    2002-SR-8.4.2.2.2-9, 2002-SR-14.8.16.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1421-goto-depending-numeric-function:
*> INTEGER is an integer function, and INTEGER(2.5) is 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1421NGC.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO P1 P2 DEPENDING ON FUNCTION INTEGER(2.5).
           STOP RUN.
       P1.
           DISPLAY "P1".
           STOP RUN.
       P2.
           DISPLAY "P2".
           STOP RUN.
