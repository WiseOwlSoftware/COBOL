      *>--- conformance-case
      *> id: r85-quotation-mark-not-doubled
      *> rules: [1985-SR-IV.4.2.2.2.1.2-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-quotation-mark-not-doubled-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.1.2 SR2: "If character-1 is to represent the
      *> quotation mark, two contiguous quotation mark characters must
      *> be used to represent a single occurrence of that character."
      *> The quotation mark between A and B is written once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAAF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "A"B".
           STOP RUN.
