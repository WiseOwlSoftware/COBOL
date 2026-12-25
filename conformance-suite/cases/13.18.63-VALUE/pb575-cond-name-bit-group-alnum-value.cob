      *>--- conformance-case
      *> id: pb575-cond-name-bit-group-alnum-value
      *> rules: [SR-13.18.63.3-10, SR-13.18.63.3-24,
      *>    2014-SR-13.18.63.2-6, 2002-SR-13.16.61.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb575-cond-names-of-national-and-bit-groups-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR10, which SR24 applies to the entry of a
      *> condition-name (§2002:13.16.61.2 SR6 and §2014:13.18.63.2 SR6
      *> say the same of every format): "If the category of the subject
      *> of the entry is boolean, literals in the VALUE clause shall be
      *> boolean literals." A GROUP-USAGE BIT group is of category
      *> boolean (§2023:13.18.29.4 GR1b). Fails if the category is
      *> taken from a PICTURE clause, which GB has not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB575A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GB GROUP-USAGE BIT.
<<        88 GB-ALNUM VALUE "101".
          05 GB-A PIC 1(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
