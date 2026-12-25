      *>--- conformance-case
      *> id: flag_02_all_move_table_depending_inside_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." d: "A MOVE statement shall be flagged when the
      *> sending and receiving operands are described by the same data
      *> description entry", and the entry "includes a subordinate
      *> OCCURS … DEPENDING clause, and the data item referenced by
      *> that OCCURS … DEPENDING clause is subordinate to the data
      *> description entry referenced by the operands".
      *> N, the item of the DEPENDING phrase, stands outside of G. The
      *> directive is the same: the control of
      *> flag_02_all_move_table_depending_inside, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF05C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 G.
          05 M PIC 9 VALUE 3.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "A" TO T(1) T(2) T(3)
       >>FLAG-02 ALL ON
<<         MOVE G TO G
           DISPLAY T(1) T(2) T(3)
           STOP RUN.
