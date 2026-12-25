      *>--- conformance-case
      *> id: flag_02_set_an_index_to_an_integer_item
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_set_an_index_to_an_integer_item_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 e (§2014:7.3.11.3 GR4 e): a SET statement
      *> "that specifies an index as the receiving field shall be
      *> flagged when checking for EC-RANGE-INDEX is enabled".
      *> The receiving field is the index. The control,
      *> flag_02_set_an_index_to_an_integer_item_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every SET
      *> statement that names an index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F02SIDX.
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
<<         SET IX TO N
           MOVE N TO N-X
           DISPLAY N-X EL(IX)
           STOP RUN.
