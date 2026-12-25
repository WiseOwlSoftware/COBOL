      *>--- conformance-case
      *> id: flag_02_set_of_two_receiving_fields
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_set_of_two_receiving_fields_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) e: a SET statement
      *> "that specifies an index as the receiving field shall be
      *> flagged when checking for EC-RANGE-INDEX is enabled". Only the
      *> second receiving field is an index. In the control, both
      *> receiving fields are integer data items.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that looks at the first
      *> receiving field alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F2S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB VALUE "ABC".
          05 EL PIC X OCCURS 3 INDEXED BY IX IY.
       01 N PIC 9 VALUE 3.
       01 M PIC 9 VALUE 3.
       01 N-X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           SET IY TO 2
       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON
       >>TURN EC-RANGE-INDEX CHECKING ON
<<         SET N IX TO IY
           MOVE N TO N-X
           DISPLAY N-X EL(IX)
           STOP RUN.
