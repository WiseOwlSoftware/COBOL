      *>--- conformance-case
      *> id: sort-input-procedure-in-the-declaratives-control-at-85
      *> rules: [1985-GR-VII.4.6.4-3, 1985-GR-VIII.4.8.4-3,
      *>    1985-GR-IX.4.8.4-3, 1985-GR-XIII.4.8.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> sort-input-procedure-in-the-declaratives: the input
      *> procedure of the SORT statement is a nondeclarative paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USESRTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "USESRTCF1.dat".
           SELECT SW ASSIGN TO "USESRTCSW.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC 9(4).
       SD SW.
       01 SW-R PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DP1.
           MOVE 2 TO SW-R.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           SORT SW ON ASCENDING KEY SW-R INPUT PROCEDURE MP1
               GIVING F1.
           DISPLAY "OK".
           STOP RUN.
       M2 SECTION.
       MP1.
           MOVE 1 TO SW-R.
