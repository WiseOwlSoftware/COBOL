      *>--- conformance-case
      *> id: 1985-GR-VII_3_6_1-p1-use-85
      *> rules: [1985-GR-VII.3.6.1-p1, 1985-GR-VII.4.2.1-p1,
      *>    1985-GR-VII.4.2.4-p1, 1985-GR-VII.4.3.1-p1,
      *>    1985-GR-VII.4.7.1-p1, 1985-FMT-VII.3.6.2]
      *> accept: [85]
      *> requires: [A.3-28, A.3-29, A.3-30, A.3-34, A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "an OPEN statement is attempted on a file
      *> previously closed with lock"
      *> Label records, OPEN of two files, the CLOSE forms (REEL,
      *> UNIT FOR REMOVAL, NO REWIND, LOCK); an OPEN of a file closed
      *> with lock ends 38 in the USE procedure. Whether the file is on
      *> a reel/unit medium is the implementor's mapping of the ASSIGN
      *> literal (§1985:VII.2.3.4 GR3), and the status of a CLOSE REEL,
      *> UNIT or NO REWIND is 07 only on a non-reel/unit medium
      *> (§1985:VII.1.3.5: "the referenced file is on a non-reel/unit
      *> medium"), 00 otherwise: the test shows the status class, 0,
      *> successful either way. OPEN REVERSED and OPEN NO REWIND are
      *> left out: §1985:VII.4.3.4 GR10, "The NO REWIND and REVERSED
      *> phrases will be ignored if they do not apply to the storage
      *> medium", so what they read depends on the medium.
      *> Sibling of the withdrawn 1985-GR-VII_3_6_1-p1 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQOCU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "S13SEQOC.DAT"
               FILE STATUS IS WS-STAT.
           SELECT PFILE ASSIGN TO "S13PRINT.DAT"
               FILE STATUS IS WS-PSTAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC PIC X(4).
       FD  PFILE
           LABEL RECORD IS OMITTED.
       01  PREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT  PIC XX.
       01  WS-PSTAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SF-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SFILE.
       SF-ERR-P.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT SFILE PFILE.
           DISPLAY "OPEN TWO " WS-STAT " " WS-PSTAT.
           MOVE "AAAA" TO SREC. WRITE SREC.
           MOVE "BBBB" TO SREC. WRITE SREC.
           MOVE "L1" TO PREC. WRITE PREC AFTER ADVANCING 1 LINE.
           MOVE "L3" TO PREC. WRITE PREC AFTER ADVANCING 2 LINES.
           MOVE "P2" TO PREC. WRITE PREC AFTER ADVANCING PAGE.
           CLOSE PFILE.
           CLOSE SFILE REEL.
           DISPLAY "CLOSE REEL " WS-STAT(1:1).
           CLOSE SFILE UNIT FOR REMOVAL.
           DISPLAY "CLOSE UNIT REMOVAL " WS-STAT(1:1).
           CLOSE SFILE.
           DISPLAY "CLOSE " WS-STAT.
           OPEN EXTEND SFILE.
           MOVE "CCCC" TO SREC. WRITE SREC.
           CLOSE SFILE WITH NO REWIND.
           DISPLAY "CLOSE NO REWIND " WS-STAT(1:1).
           OPEN INPUT SFILE.
           DISPLAY "OPEN INPUT " WS-STAT.
           CLOSE SFILE WITH LOCK.
           DISPLAY "CLOSE LOCK " WS-STAT.
           OPEN INPUT SFILE.
           DISPLAY "UNREACHED".
           STOP RUN.
