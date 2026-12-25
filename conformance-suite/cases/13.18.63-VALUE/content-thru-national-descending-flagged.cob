      *>--- conformance-case
      *> id: content-thru-national-descending-flagged
      *> rules: [SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>    2002-SR-13.16.61.2-28]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: content_thru_national_ascending
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR38 b): "when literal-5 is of class
      *> alphanumeric or national, and the runtime collating sequence is
      *> known, the value of literal-5 shall be less than the value of
      *> literal-6." (§2014:13.18.63.2 SR31 and §2002:13.16.61.2 SR28 say
      *> the same.) The literals are national and descend in the alphabet
      *> NAT, which is defined by its literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTNATD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT FOR NATIONAL IS N"A" N"B" N"C" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY PIC N.
<<         88 VALUES N"C" THRU N"A" IN NAT VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
