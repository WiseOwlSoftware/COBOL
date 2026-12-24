      *>--- conformance-case
      *> id: pb7675_turn_level2_edition_names
      *> rules: [2002-GR-7.2.19.3-3]
      *> accept: [2002]
      *> requires: [2002-B.3-5]
      *> source-format: fixed
      *>---
      *> kb/Work PB7675 - a level-2 name in >>TURN stands for the
      *> level-3 names of the edition's own list.
      *>   cite.py: OK  §2002:7.2.19.3 GR3  "If exception-name-1 is one
      *>   of the level-2 exception-names, the effect is as if that
      *>   TURN directive were specified containing all
      *>   exception-names that are subordinate to that level-2
      *>   exception-name"
      *> The EC-DATA level-3 names of §2002:14.5.12.1 are
      *> EC-DATA-CONVERSION, EC-DATA-IMP, EC-DATA-INCOMPATIBLE and
      *> EC-DATA-PTR-NULL. EC-DATA-OVERFLOW is a name §2014 added, so
      *> at 2002 this TURN does not enable it and it is not an
      *> exception condition of the program at all; a float receiver's
      *> alignment is the implementor's (§2002:14.5.8 GR2), with no
      *> exception condition named.
      *> Leg 1 fails if the TURN does not enable EC-DATA-INCOMPATIBLE
      *> (no CAUGHT line, or the run ends on the fatal condition):
      *> §2002:14.8.24.3 GR4b sets it for a sending operand that is not
      *> numeric. Leg 2 fails if EC-DATA is expanded with a later
      *> edition's names: the MOVE then raises EC-DATA-OVERFLOW, which
      *> prints a second CAUGHT line (or ends the run when no
      *> declarative takes it). The 2014 and 2023 leg, where the MOVE
      *> does raise EC-DATA-OVERFLOW, is
      *> cases/7.3.25-TURN/pb7675_turn_level2_ec_data_overflow.
       >>TURN EC-DATA CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7675A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FL USAGE FLOAT-LONG VALUE 1.0E300.
       01 FS USAGE FLOAT-SHORT.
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
