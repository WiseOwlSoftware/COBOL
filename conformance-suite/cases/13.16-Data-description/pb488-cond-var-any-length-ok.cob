*>--- conformance-case
*> id: pb488-cond-var-any-length-ok
*> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb488-cond-var-any-length:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-ANY-LENGTH-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
           CALL "PB488-COND-VAR-ANY-LENGTH-SU-C" USING ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-ANY-LENGTH-SU-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB488-COND-VAR-ANY-LENGTH-SU-C.
       END PROGRAM PB488-COND-VAR-ANY-LENGTH-C.
