      *>--- conformance-case
      *> id: suite14_ordering_name_in_standard_compare
      *> rules: [SR-12.3.7.3-9, 2014-SR-12.3.6.2-9, SR-12.3.7.3-11,
      *>    2014-SR-12.3.6.2-11, 2002-SR-12.2.6.2-9,
      *>    2014-GR-8.3.1.1.1-p2]
      *> accept: {from: 2002}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR9: "Ordering-name-1 may be specified only in
      *> the STANDARD-COMPARE intrinsic function."
      *> The ordering-name is written in STANDARD-COMPARE, the only
      *> place the rule admits. The order of the table is its own, so
      *> two equal values are compared. The control of the cases that
      *> write it elsewhere.
      *> §2014:8.3.1.1.1 p2 lists the types of user-defined words. OT is
      *> an ordering-name: the program declares and uses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1XUT66O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT IS SUITE-ORDER-TABLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 R PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION STANDARD-COMPARE(X "A" OT) TO R
           DISPLAY R
           STOP RUN.
