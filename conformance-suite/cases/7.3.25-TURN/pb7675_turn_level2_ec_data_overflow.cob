      *>--- conformance-case
      *> id: pb7675_turn_level2_ec_data_overflow
      *> rules: [GR-7.3.25.4-3, GR-14.9.25.4-6, 2014-GR-7.3.20.3-3,
      *>    GR-14.6.13.1.6-T13.18, 2014-GR-14.6.12.1.5-T14.14,
      *>    2014-GR-14.9.24.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7675 - a level-2 name in >>TURN stands for the
      *> level-3 names of the edition's own list, and from 2014 that
      *> list has EC-DATA-OVERFLOW.
      *>   cite.py: OK  §2023:7.3.25.4 GR3  "if exception-name-1 is
      *>   one of the level-2 exception-names, the effect is as if that
      *>   TURN directive were specified containing all exception-names
      *>   that are subordinate to that level-2 exception-name"
      *>   cite.py: OK  §2014:7.3.20.3 GR3  "If exception-name-1 is one
      *>   of the level-2 exception-names, the effect is as if that
      *>   TURN directive were specified containing all
      *>   exception-names that are subordinate to that level-2
      *>   exception-name"
      *>   cite.py: OK  §2014:14.9.24.3 GR6d.4.a  "If the algebraic
      *>   value of the sending operand is farther from zero than is
      *>   permitted by the usage specifications of the receiving data
      *>   item, the EC-DATA-OVERFLOW exception condition is set to
      *>   exist"
      *> (the same rule is §2023:14.9.25.4 GR6d.4.a). The receiver is
      *> FLOAT-BINARY-32, a standard floating-point usage, and 1.0E300
      *> is farther from zero than binary32 permits.
      *> Leg 1 fails if the TURN does not enable EC-DATA-INCOMPATIBLE.
      *> Leg 2 fails if EC-DATA does not cover EC-DATA-OVERFLOW here:
      *> no CAUGHT line follows FLOAT. The 2002 leg, where EC-DATA has
      *> no OVERFLOW child and the MOVE raises nothing, is
      *> cases/7.2.19@2002-TURN-DIRECTIVE/pb7675_turn_level2_edition_names.
       >>TURN EC-DATA CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7675B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FL USAGE FLOAT-BINARY-64 VALUE 1.0E300.
       01 FS USAGE FLOAT-BINARY-32.
       01 BAD-X PIC X(3) VALUE "ABC".
       01 BAD-N REDEFINES BAD-X PIC 9(3).
       01 GOOD-N PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-DATA SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA.
       D-DATA-P.
           DISPLAY "CAUGHT " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           DISPLAY "INCOMPATIBLE".
           MOVE BAD-N TO GOOD-N.
           DISPLAY "FLOAT".
           MOVE FL TO FS.
           DISPLAY "DONE".
           STOP RUN.
