      *>--- conformance-case
      *> id: flag_02_all_set_index_checked_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." e: a SET statement "that specifies an index as
      *> the receiving field shall be flagged when checking for
      *> EC-RANGE-INDEX is enabled".
      *> Checking is enabled for another condition only. The directive
      *> is the same: the control of flag_02_all_set_index_checked,
      *> which fails when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF06C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB VALUE "ABC".
          05 EL PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 ALL ON
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
<<         SET IX TO 2
           DISPLAY EL(IX)
           STOP RUN.
