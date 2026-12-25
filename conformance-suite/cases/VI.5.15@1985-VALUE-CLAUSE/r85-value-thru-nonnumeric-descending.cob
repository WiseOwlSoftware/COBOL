      *>--- conformance-case
      *> id: r85-value-thru-nonnumeric-descending
      *> rules: [1985-GR-VI.5.15.5-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the two literals are in the entry"}
      *> control: r85-value-thru-nonnumeric-descending-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.5 GR2: "Wherever the THRU phrase is used,
      *> literal-2 must be less than literal-3." The literals are
      *> nonnumeric and Z is greater than A in the collating sequence
      *> of the program, STANDARD-1.
      *> Fails if only numeric literals are compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5THD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "M".
<<         88  C VALUE "Z" THRU "A".
       PROCEDURE DIVISION.
       P1.
           IF C DISPLAY "C" ELSE DISPLAY "NOT C".
           STOP RUN.
