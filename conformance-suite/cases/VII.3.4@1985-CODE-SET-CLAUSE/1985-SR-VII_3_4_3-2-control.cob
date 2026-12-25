      *>--- conformance-case
      *> id: 1985-SR-VII_3_4_3-2-control
      *> rules: [1985-SR-VII.3.4.3-2]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.4.3 SR2: "The alphabet-name clause referenced by
      *> the CODE-SET clause must not specify the literal phrase." The
      *> program without the violation; the control of
      *> 1985-SR-VII_3_4_3-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85AGC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85AGC1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 CODE-SET IS A1.
       01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
