      *>--- conformance-case
      *> id: pb5200_use_mode_of_open_refused_closed_with_lock_38-use-85
      *> rules: [1985-GR-VII.4.3.4-26, 1985-GR-VII.4.6.4-5, 1985-GR-VIII.4.8.4-5, 1985-GR-IX.4.8.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.6.4 GR5: "for any file open in the output mode
      *> or in the process of being opened in the output mode"
      *> §1985:VII.4.3.4 GR26: "Any applicable USE AFTER EXCEPTION
      *> procedure is executed"
      *> An OPEN OUTPUT refused 38 (the file was closed with lock) is
      *> in the process of being opened in the output mode, so the
      *> USE ON OUTPUT procedure runs, not the one ON INPUT.
      *> Sibling of the withdrawn
      *> pb5200_use_mode_of_open_refused_closed_with_lock_38 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5200CU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FL ASSIGN TO "pb5200c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FL.
       01  LR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UI SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       UI-P.
           DISPLAY "USE INPUT " ST.
       UO SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       UO-P.
           DISPLAY "USE OUTPUT " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FL.
           MOVE "ABCD" TO LR.
           WRITE LR.
           CLOSE FL WITH LOCK.
           OPEN OUTPUT FL.
           DISPLAY "UNREACHED".
           STOP RUN.
