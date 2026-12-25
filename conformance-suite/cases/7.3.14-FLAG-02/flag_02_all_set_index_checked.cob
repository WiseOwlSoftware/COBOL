      *>--- conformance-case
      *> id: flag_02_all_set_index_checked
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_all_set_index_checked_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." e: a SET statement "that specifies an index as
      *> the receiving field shall be flagged when checking for
      *> EC-RANGE-INDEX is enabled".
      *> Checking for EC-RANGE-INDEX is enabled. The control,
      *> flag_02_all_set_index_checked_control, has the same directive,
      *> and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB VALUE "ABC".
          05 EL PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 ALL ON
       >>TURN EC-RANGE-INDEX CHECKING ON
<<         SET IX TO 2
           DISPLAY EL(IX)
           STOP RUN.
