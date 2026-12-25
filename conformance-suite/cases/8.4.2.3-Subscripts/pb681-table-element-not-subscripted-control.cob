*>--- conformance-case
*> id: pb681-table-element-not-subscripted-control
*> rules: [SR-8.4.2.3.3-5, 2014-SR-8.4.1.2.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb681-table-element-not-subscripted:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB681NTES-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC X(8).
       01  T.
           05 R OCCURS 3.
              10 E PIC X OCCURS 3 VALUE "A".
                 88 E-Y VALUE "Y".
       PROCEDURE DIVISION.
    MOVE E (1 1) TO B.
           DISPLAY B.
           STOP RUN.
