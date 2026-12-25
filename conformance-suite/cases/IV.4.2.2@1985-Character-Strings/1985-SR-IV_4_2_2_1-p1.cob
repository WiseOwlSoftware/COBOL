      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1-p1
      *> rules: [1985-SR-IV.4.2.2.1-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-IV_4_2_2_1-p1-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1 p1: "A COBOL word is a character-string of
      *> not more than 30 characters".
      *> The marked entry has a data-name of 31; the name in its
      *> control is one letter shorter.
      *> Fails if the length is measured of a procedure-name only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W31REF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A23456789-123456789-123456789AB
               PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "DONE".
           STOP RUN.
