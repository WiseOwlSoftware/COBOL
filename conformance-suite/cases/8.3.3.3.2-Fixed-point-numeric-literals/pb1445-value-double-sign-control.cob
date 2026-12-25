*>--- conformance-case
*> id: pb1445-value-double-sign-control
*> rules: [SR-8.3.3.3.2-2, 2014-SR-8.3.1.2.2.1-2,
*>    2002-SR-8.3.1.2.2.1-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1445-value-double-sign:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445DS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
        01 B PIC S9 VALUE -5.
       PROCEDURE DIVISION.
            DISPLAY "OK"
           STOP RUN.
