      *>--- conformance-case
      *> id: suite14_ordering_name_in_standard_compare
      *> rules: [SR-12.3.7.3-9, 2014-SR-12.3.6.2-9, SR-12.3.7.3-11,
      *>    2014-SR-12.3.6.2-11]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR9: "Ordering-name-1 may be specified only in
      *> the STANDARD-COMPARE intrinsic function."
      *> The ordering-name is written in STANDARD-COMPARE, the only
      *> place the rule admits: A collates before B. The control of the
      *> cases that write it elsewhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1XUT66O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT IS "ISO14651_2010_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 R PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION STANDARD-COMPARE(X "B" OT) TO R
           DISPLAY R
           STOP RUN.
