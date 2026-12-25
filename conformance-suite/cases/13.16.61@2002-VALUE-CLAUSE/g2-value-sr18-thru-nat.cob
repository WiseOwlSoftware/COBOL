      *>--- conformance-case
      *> id: g2-value-sr18-thru-nat
      *> rules: [2002-SR-13.16.61.2-18, 2014-SR-13.18.63.2-21,
      *>    SR-13.18.63.3-26]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value_national_range_in_a_known_sequence
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR18 b) (§2014:13.18.63.2 SR21,
      *> §2023:13.18.63.3 SR26): "when literal-2 is of class alphanumeric
      *> or national, and the runtime collating sequence is known, the
      *> value of literal-2 shall be less than the value of literal-3."
      *> The alphabet NAT is defined by its literals, so the sequence is
      *> known in every implementation: C is after A. Fails if the
      *> descending national range is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VR18N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT FOR NATIONAL IS N"A" N"B" N"C" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN PIC N.
<<         88 N-MID VALUE N"C" THRU N"A" IN NAT
              WHEN SET TO FALSE N"D".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"B" TO NN.
           DISPLAY "NOT REFUSED".
           STOP RUN.
