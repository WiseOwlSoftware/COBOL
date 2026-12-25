      *>--- conformance-case
      *> id: pb728-cond-name-bit-group-through
      *> rules: [SR-13.18.63.3-29, 2014-SR-13.18.63.2-24,
      *>    2002-SR-13.16.61.2-21]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb575-cond-names-of-national-and-bit-groups-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR29 (§2002:13.16.61.2 SR21 and
      *> §2014:13.18.63.2 SR24 say the same): "If the category of the
      *> subject of the entry is boolean, the THROUGH phrase shall not
      *> be specified." A GROUP-USAGE BIT group is of category boolean
      *> (§2023:13.18.29.4 GR1b). Fails if only an elementary item with
      *> a picture of 1 counts as boolean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB728A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GB GROUP-USAGE BIT.
<<        88 GB-RANGE VALUE B"000" THRU B"111".
          05 GB-A PIC 1(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
