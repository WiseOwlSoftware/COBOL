      *>--- conformance-case
      *> id: flag_02_set_an_index_to_an_integer_item_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 e (§2014:7.3.11.3 GR4 e): a SET statement
      *> "that specifies an index as the receiving field shall be
      *> flagged when checking for EC-RANGE-INDEX is enabled".
      *> The receiving field is an integer item, the index is the
      *> sending one. The directive is the same: the control of
      *> flag_02_set_an_index_to_an_integer_item, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F02SITM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB VALUE "ABC".
          05 EL PIC X OCCURS 3 INDEXED BY IX.
       01 N PIC 9 VALUE 3.
       01 N-X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2
       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON
       >>TURN EC-RANGE-INDEX CHECKING ON
<<         SET N TO IX
           MOVE N TO N-X
           DISPLAY N-X EL(IX)
           STOP RUN.
