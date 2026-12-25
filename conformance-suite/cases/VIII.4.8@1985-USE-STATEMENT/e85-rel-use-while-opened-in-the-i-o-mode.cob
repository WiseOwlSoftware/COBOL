      *>--- conformance-case
      *> id: e85-rel-use-while-opened-in-the-i-o-mode
      *> rules: [1985-GR-VIII.4.8.4-5, 1985-GR-IX.4.8.4-5,
      *>    1985-GR-VII.4.6.4-5]
      *> accept: [85]
      *> requires: [A.3-32, A.3-36]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.8.4 GR5d: "If I-O is specified, the associated
      *> procedure is executed when the condition described in the USE
      *> statement occurs for any file open in the I-O mode or in the
      *> process of being opened in the I-O mode". The OPEN I-O of a
      *> file that is not present ends with 35 (§1985:VIII.1.3.4), so
      *> the file is never open in a mode: the I-O procedure runs, not
      *> the one for INPUT, which is written first. A compiler that takes
      *> only the mode of files that are open runs none. The procedure
      *> ends the run unit, so what the implementor does after a critical
      *> status decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85UIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85UIO-ABSENT.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-IN-P.
           DISPLAY "USE INPUT " ST.
           STOP RUN.
       D-IO SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       D-IO-P.
           DISPLAY "USE I-O " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "--" TO ST
           OPEN I-O F
           DISPLAY "NOT REACHED"
           STOP RUN.
