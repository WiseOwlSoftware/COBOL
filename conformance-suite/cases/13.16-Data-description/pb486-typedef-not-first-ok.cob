*>--- conformance-case
*> id: pb486-typedef-not-first-ok
*> rules: [SR-13.16.3-4, 2014-SR-13.16.2-4, 2014-FMT-13.18.58.1, 2014-GR-13.18.33.3-1,
*>    2014-FMT-13.16.1, FMT-13.16.2, GR-13.18.33.4-1, 2014-GR-13.12-p1,
*>    GR-13.12-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb486-typedef-not-first:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB486TD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF PIC X(4).
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO V
           DISPLAY V
           STOP RUN.
