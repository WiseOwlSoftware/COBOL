      *>--- conformance-case
      *> id: pb6888-rel-critical-use-85
      *> rules: [1985-GR-VIII.1.3.4-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of pb5924-rel-critical-after-use-85. §1985:VIII.1.3.4 p3:
      *> "any that begin with the digit 3 or 4": the OPEN INPUT of a relative file that is not
      *> there ends with an I-O status of class 3, a critical one, and the applicable USE AFTER
      *> STANDARD EXCEPTION procedure runs with the status already set. The procedure ends the
      *> run unit with STOP RUN, so the action the implementor determines after it has nothing to
      *> decide; the statement after the OPEN is not reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "NOSUCHREL6888.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT RFILE.
           DISPLAY "NOT REACHED".
           STOP RUN.
