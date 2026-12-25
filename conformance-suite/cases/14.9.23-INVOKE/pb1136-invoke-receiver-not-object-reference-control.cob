*>--- conformance-case
*> id: pb1136-invoke-receiver-not-object-reference-control
*> rules: [SR-14.9.23.3-1, 2014-SR-14.9.22.2-1, 2002-SR-14.8.22.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1136-invoke-receiver-not-object-reference:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X5 PIC X(5).
       01 U1 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           IF U1 NOT = NULL
               INVOKE U1 "GREET"
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PB1136N1-C.
