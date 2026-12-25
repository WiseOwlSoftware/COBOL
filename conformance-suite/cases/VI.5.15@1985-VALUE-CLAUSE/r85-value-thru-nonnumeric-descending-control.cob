      *>--- conformance-case
      *> id: r85-value-thru-nonnumeric-descending-control
      *> rules: [1985-GR-VI.5.15.5-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-value-thru-nonnumeric-descending: the range
      *> goes from A to Z (§1985:VI.5.15.5 GR2) and holds M, the value
      *> of X, so C is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5THDC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "M".
           88  C VALUE "A" THRU "Z".
       PROCEDURE DIVISION.
       P1.
           IF C DISPLAY "C" ELSE DISPLAY "NOT C".
           STOP RUN.
