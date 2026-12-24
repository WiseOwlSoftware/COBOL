      *>--- conformance-case
      *> id: pb140_close_status-relative-use-85
      *> rules: [1985-GR-VIII.4.2.4-1, 1985-GR-VIII.4.2.4-3, 1985-GR-VIII.4.2.4-4, 1985-GR-VIII.4.2.4-6]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of pb140_close_status, for the 1985 rules of VIII.4.2.4, with S and G
      *> relative files: every successful CLOSE and the OPTIONAL file legs come first; the one critical status of
      *> the run, 42 of a CLOSE of a file that is not in an open mode (GR1: "A CLOSE statement may only be executed for a
      *> file in an open mode."; a CLOSE leaves the open mode, GR6), is displayed by the USE procedure of S, which ends
      *> the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140CSU.
      *> §1985:VIII.4.2.4 GR4: "If an optional input file is not present, no end-of-file processing is performed for
      *> the file and the file position indicator is unchanged": the CLOSE of the absent OPTIONAL file G answers 00.
      *> GR6: following the successful CLOSE the file is removed from the open mode, so it opens again (00, never the
      *> 41 of an OPEN of an open file) and a second CLOSE of it is unsuccessful (GR1).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb140cs.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL G ASSIGN TO "pb140csg.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-GT.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       FD G.
       01 G-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-GT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       S-ERR-PARA.
           DISPLAY "CLOSE2=" WS-ST
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN.
           OPEN OUTPUT S
           DISPLAY "OPENS=" WS-ST
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S
           DISPLAY "CLOSE1=" WS-ST
           OPEN INPUT S
           DISPLAY "REOPEN=" WS-ST
           CLOSE S
           DISPLAY "CLOSE3=" WS-ST
           OPEN INPUT G
           DISPLAY "OPTG=" WS-GT
           CLOSE G
           DISPLAY "GCLOSE=" WS-GT
           CLOSE S
           DISPLAY "NOT REACHED"
           STOP RUN.
