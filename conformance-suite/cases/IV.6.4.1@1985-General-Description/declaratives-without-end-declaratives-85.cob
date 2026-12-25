      *>--- conformance-case
      *> id: declaratives-without-end-declaratives-85
      *> rules: [1985-SR-IV.6.4.1.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: declaratives-without-end-declaratives-85-control
      *>---
      *> §1985:IV.6.4.1.1 p1: declarative sections "must be grouped at
      *> the beginning of the Procedure Division preceded by the key
      *> word DECLARATIVES and followed by the key words END
      *> DECLARATIVES". No END DECLARATIVES follows the portion that
      *> the marked line opens.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCLNOEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DCLNOEND.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       PROCEDURE DIVISION.
<<     DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "ERR".
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
