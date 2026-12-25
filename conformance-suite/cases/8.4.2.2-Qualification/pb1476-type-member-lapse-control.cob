*>--- conformance-case
*> id: pb1476-type-member-lapse-control
*> rules: [SR-8.4.2.2.1-4, 2014-SR-8.4.1.1-4, 2002-SR-8.4.1.1-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1476-type-member-lapse: no TYPE clause references
*> T1, so the X below it is no other definition, and X is the item of G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1476NLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 X PIC X.
       01 T2 TYPEDEF.
          05 R PIC X.
       01 G.
          05 X PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X
           STOP RUN.
