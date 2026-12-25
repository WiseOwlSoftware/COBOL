*>--- conformance-case
*> id: pb73-move-alphabetic-view-to-boolean-control
*> rules: [GR-8.4.3.3.4-2, GR-8.4.3.3.4-6, SR-14.9.25.3-10,
*>    2014-SR-14.9.24.2-10, 2014-GR-8.4.2.3.3-6,
*>    2002-GR-8.4.2.3.3-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb73-move-alphabetic-view-to-boolean:
*> the same statement with an alphanumeric item, whose positions
*> are alphanumeric and may be moved to a boolean item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB73AVBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A  PIC A(4)  VALUE "ABCD".
       01 WS-X  PIC X(4)  VALUE "0110".
       01 WS-B  PIC 1(2).
       PROCEDURE DIVISION.
           MOVE WS-X(1:2) TO WS-B.
           IF WS-B = B"01" DISPLAY "MOVED" END-IF.
           STOP RUN.
