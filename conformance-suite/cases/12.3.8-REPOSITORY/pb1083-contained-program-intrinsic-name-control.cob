*>--- conformance-case
*> id: pb1083-contained-program-intrinsic-name-control
*> rules: [SR-12.3.8.3-12, 2014-GR-12.3.3-1, 2014-SR-12.3.7.2-12,
*>    2002-SR-12.2.7.2-12]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1083-contained-program-intrinsic-name: the contained program has a name of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083CQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MOD INTRINSIC.
       PROCEDURE DIVISION.
           CALL "MODP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODP.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM MODP.
       END PROGRAM PB1083CQ.
