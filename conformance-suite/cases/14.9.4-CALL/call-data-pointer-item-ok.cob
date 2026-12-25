      *>--- conformance-case
      *> id: call-data-pointer-item-ok
      *> rules: [2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1, SR-14.9.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of call-data-pointer-item: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDPIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM "CDPIS"
           CALL PP
           STOP RUN.
       END PROGRAM CDPIM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDPIS.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM CDPIS.
