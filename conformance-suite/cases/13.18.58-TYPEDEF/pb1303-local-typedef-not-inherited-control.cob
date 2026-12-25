*>--- conformance-case
*> id: pb1303-local-typedef-not-inherited-control
*> rules: [GR-13.18.58.4-3, SR-8.4.6.2.1-p1, GR-8.4.6.2.2-p2,
*>    2014-GR-13.18.58.3-3, 2014-GR-8.4.5.1.1-p2,
*>    2002-GR-13.16.56.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1303-local-typedef-not-inherited: the type declaration
*> has the GLOBAL clause, so the contained program finds it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1303N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF GLOBAL.
          05 A PIC X(2) VALUE "GL".
       PROCEDURE DIVISION.
           CALL "INNER1303"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1303.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM INNER1303.
       END PROGRAM PB1303N1.
