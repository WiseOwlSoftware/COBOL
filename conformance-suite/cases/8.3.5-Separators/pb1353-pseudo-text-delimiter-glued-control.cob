*>--- conformance-case
*> id: pb1353-pseudo-text-delimiter-glued-control
*> rules: [SR-8.3.5-6, 2014-SR-8.3.2-8, 2014-SR-8.3.2-6,
*>    2002-SR-8.3.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1353-pseudo-text-delimiter-glued:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1353DG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
            REPLACE ==XX1== BY ==AAA==.
           DISPLAY XX1.
           STOP RUN.
