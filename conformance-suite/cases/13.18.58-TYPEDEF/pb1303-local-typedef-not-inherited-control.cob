*>--- conformance-case
*> id: pb1303-local-typedef-not-inherited-control
*> rules: [GR-13.18.58.4-3, 2014-GR-13.18.58.3-3, 2002-GR-13.16.56.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1303-local-typedef-not-inherited: the same program with the type described GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1303N1K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF GLOBAL.
          05 A PIC X(2) VALUE "GL".
       PROCEDURE DIVISION.
           CALL "INNER1303K"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1303K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R TYPE T.
       PROCEDURE DIVISION.
           DISPLAY A OF R
           GOBACK.
       END PROGRAM INNER1303K.
       END PROGRAM PB1303N1K.
