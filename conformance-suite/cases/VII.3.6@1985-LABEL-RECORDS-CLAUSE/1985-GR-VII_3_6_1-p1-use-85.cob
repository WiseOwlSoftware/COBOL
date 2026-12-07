      *>--- conformance-case
      *> id: 1985-GR-VII_3_6_1-p1-use-85
      *> rules: [1985-GR-VII.3.6.1-p1, 1985-GR-VII.4.2.1-p1,
      *>    1985-GR-VII.4.2.4-p1, 1985-GR-VII.4.3.1-p1,
      *>    1985-GR-VII.4.7.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "an OPEN statement is attempted on a file
      *> previously closed with lock"
      *> Label records, OPEN of two files, the CLOSE forms (REEL,
      *> UNIT FOR REMOVAL, NO REWIND, LOCK), OPEN REVERSED and NO
      *> REWIND; an OPEN of a file closed with lock ends 38 in the
      *> USE procedure.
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
           DISPLAY "CLOSE REEL " WS-STAT.
           CLOSE SFILE UNIT FOR REMOVAL.
           DISPLAY "CLOSE UNIT REMOVAL " WS-STAT.
           CLOSE SFILE.
           DISPLAY "CLOSE " WS-STAT.
           OPEN EXTEND SFILE.
           MOVE "CCCC" TO SREC. WRITE SREC.
           CLOSE SFILE WITH NO REWIND.
           DISPLAY "CLOSE NO REWIND " WS-STAT.
           OPEN INPUT SFILE REVERSED.
           DISPLAY "OPEN REVERSED " WS-STAT.
           READ SFILE AT END DISPLAY "END".
           DISPLAY "REV READ1 " SREC.
           READ SFILE AT END DISPLAY "END".
           DISPLAY "REV READ2 " SREC.
           CLOSE SFILE.
           OPEN INPUT SFILE WITH NO REWIND.
           DISPLAY "OPEN NO REWIND " WS-STAT.
           READ SFILE AT END DISPLAY "END".
           DISPLAY "NR READ1 " SREC.
           CLOSE SFILE WITH LOCK.
           DISPLAY "CLOSE LOCK " WS-STAT.
           OPEN INPUT SFILE.
           DISPLAY "UNREACHED".
           STOP RUN.
