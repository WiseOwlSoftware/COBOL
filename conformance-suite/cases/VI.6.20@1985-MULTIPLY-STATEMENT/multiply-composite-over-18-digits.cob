      *>--- conformance-case
      *> id: multiply-composite-over-18-digits
      *> rules: [1985-SR-VI.6.20.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: multiply-composite-over-18-digits-control
      *>---
      *> §1985:VI.6.20.3 SR3: the composite of operands "must not contain
      *> more than 18 digits". A1 has 18 digits before the point and B1
      *> one after it: 19, the first number beyond the limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC 9(18) VALUE 1.
       01 B1 PIC V9 VALUE 0.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MULTIPLY 2 BY A1 B1.
           DISPLAY "DONE".
           STOP RUN.
