      *>--- conformance-case
      *> id: g2-value-sr19-false-nat
      *> rules: [2002-SR-13.16.61.2-19, 2014-SR-13.18.63.2-22,
      *>    SR-13.18.63.3-27]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value_national_range_in_a_known_sequence
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR19 b) (§2014:13.18.63.2 SR22,
      *> §2023:13.18.63.3 SR27): with the THROUGH phrase, when literal-2
      *> is of class national and the runtime collating sequence is
      *> known, "the value of literal-4 shall not be equal to the value
      *> of any literal-2 or any value in the range of any occurrence of
      *> literal-2 through literal-3, inclusive." The alphabet NAT is
      *> defined by its literals, so the sequence is known in every
      *> implementation: B is between A and C. Fails if a national FALSE
      *> value inside the range is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VR19N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT FOR NATIONAL IS N"A" N"B" N"C" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN PIC N.
<<         88 N-MID VALUE N"A" THRU N"C" IN NAT
              WHEN SET TO FALSE N"B".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"B" TO NN.
           DISPLAY "NOT REFUSED".
           STOP RUN.
