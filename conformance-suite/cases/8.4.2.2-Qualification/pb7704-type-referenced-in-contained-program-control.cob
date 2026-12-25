*>--- conformance-case
*> id: pb7704-type-referenced-in-contained-program-control
*> rules: [SR-8.4.2.2.1-4, 2014-SR-8.4.1.1-4, 2002-SR-8.4.1.1-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb7704-type-referenced-in-contained-program: X is
*> qualified by G, so one item is named, and it holds G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF GLOBAL.
          05 X PIC X.
       01 G.
          05 X PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X OF G
           CALL "PB7704KI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704KI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GOBACK.
       END PROGRAM PB7704KI.
       END PROGRAM PB7704K.
