      *>--- conformance-case
      *> id: 1985-SR-VI_6_3_1_2-p9
      *> rules: [1985-SR-VI.6.3.1.2-p9]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_3_1_2-p9-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2: "The class-name-1 test must not be used with
      *> an item whose data description describes the item as numeric."
      *> U3 is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10Z.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U3 PIC 9(3) VALUE 123.
       01  X3 PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       P1.
<<         IF U3 IS HEXD DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
