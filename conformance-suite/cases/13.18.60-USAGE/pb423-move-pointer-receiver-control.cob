*>--- conformance-case
*> id: pb423-move-pointer-receiver-control
*> rules: [SR-13.18.60.3-9, SR-14.9.25.3-1,
*>    2014-SR-13.18.60.2-9, 2014-SR-14.9.24.2-1,
*>    2002-SR-14.8.24.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb423-move-pointer-receiver: the receiving item
*> is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB423PTRRECVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 Q PIC X(4).
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           MOVE A TO Q
           DISPLAY Q
           STOP RUN.
