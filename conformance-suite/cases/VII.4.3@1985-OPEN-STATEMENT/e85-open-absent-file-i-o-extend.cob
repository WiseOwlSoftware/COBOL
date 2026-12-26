      *>--- conformance-case
      *> id: e85-open-absent-file-i-o-extend
      *> rules: [1985-GR-VII.1.3.5-L2.3, 1985-GR-VII.4.3.4-1,
      *>     1985-GR-IX.1.3.4-L2.4, 1985-GR-IX.4.4.4-1,
      *>    1985-GR-VII.2.3.4-2, 1985-GR-IX.2.3.4-4,
      *>    1985-GR-IX.4.4.4-15]
      *> accept: [85]
      *> requires: [A.3-32, A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR1 and §1985:IX.4.4.4 GR1, table 1: OPEN I-O
      *> and OPEN EXTEND of a file that is unavailable and not
      *> optional: "Open is unsuccessful". §1985:VII.1.3.5 and
      *> §1985:IX.1.3.4: the I-O status is 35. Three files that are not
      *> present: S1 (sequential, I-O), X1 (indexed, I-O), X2 (indexed,
      *> EXTEND). Each status is shown in the USE procedure of its
      *> file, which goes on to the next OPEN; the last one ends the
      *> run, so what the implementor does after a critical status
      *> (§1985:VII.1.3.5) decides nothing. A compiler that creates the
      *> file displays a line OPENED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "E85A02S.DAT"
               FILE STATUS IS ST1.
           SELECT X1 ASSIGN TO "E85A02X1.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X1-K
               FILE STATUS IS ST2.
           SELECT X2 ASSIGN TO "E85A02X2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X2-K
               FILE STATUS IS ST3.
       DATA DIVISION.
       FILE SECTION.
       FD  S1.
       01  S1-R PIC X(4).
       FD  X1.
       01  X1-R.
           05 X1-K PIC X(4).
       FD  X2.
       01  X2-R.
           05 X2-K PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON S1.
       D1-P.
           DISPLAY "SEQUENTIAL I-O " ST1.
           OPEN I-O X1.
           DISPLAY "X1 OPENED".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X1.
       D2-P.
           DISPLAY "INDEXED I-O " ST2.
           OPEN EXTEND X2.
           DISPLAY "X2 OPENED".
           STOP RUN.
       D3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X2.
       D3-P.
           DISPLAY "INDEXED EXTEND " ST3.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN I-O S1.
           DISPLAY "S1 OPENED".
           STOP RUN.
