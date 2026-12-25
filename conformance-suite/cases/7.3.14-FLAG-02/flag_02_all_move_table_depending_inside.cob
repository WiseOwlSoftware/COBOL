      *>--- conformance-case
      *> id: flag_02_all_move_table_depending_inside
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_all_move_table_depending_inside_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." d: "A MOVE statement shall be flagged when the
      *> sending and receiving operands are described by the same data
      *> description entry", and the entry "includes a subordinate
      *> OCCURS … DEPENDING clause, and the data item referenced by
      *> that OCCURS … DEPENDING clause is subordinate to the data
      *> description entry referenced by the operands".
      *> M, the item of the DEPENDING phrase, is subordinate to G. The
      *> control, flag_02_all_move_table_depending_inside_control, has
      *> the same directive, and its marked line does not meet the
      *> condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 G.
          05 M PIC 9 VALUE 3.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON M.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "A" TO T(1) T(2) T(3)
       >>FLAG-02 ALL ON
<<         MOVE G TO G
           DISPLAY T(1) T(2) T(3)
           STOP RUN.
