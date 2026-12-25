      *>--- conformance-case
      *> id: pb575-cond-name-national-group-alnum-value
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5, SR-13.18.63.3-24]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb575-cond-names-of-national-and-bit-groups-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR5: "If the item is of category national or
      *> national-edited, literals in the VALUE clause shall be
      *> national literals." §2002:13.16.61.2 SR5 and §2014:13.18.63.2
      *> SR5 say it of an item of class national. A GROUP-USAGE
      *> NATIONAL group is of class and category national
      *> (§2023:13.18.29.4 GR2b). Fails if the class is taken from a
      *> PICTURE clause, which NG has not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB575B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
<<        88 N-ALNUM VALUE "AB".
          05 E2 PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
