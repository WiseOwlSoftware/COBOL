      *>--- conformance-case
      *> id: 1985-GR-VII_1_3_5-p3-use-85
      *> rules: [1985-GR-VII.1.3.5-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "any that begin with the digit 3 or 4"
      *> §1985:VII.1.3.5: "because an OPEN statement with the INPUT,
      *> I-O, or EXTEND phrase is attempted on a non-optional file
      *> that is not present"
      *> A status beginning with 3 is critical: the OPEN INPUT of a
      *> non-optional file that is not present ends 35 and the USE
      *> procedure ends the run unit, leaving the implementor nothing
      *> to decide.
      *> Sibling of the withdrawn pb5924-seq-critical-after-use-85
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRITUSEU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "NOSUCH85P3U.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT " CLASS " WS-STAT (1:1).
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT SFILE.
           DISPLAY "UNREACHED".
           STOP RUN.
