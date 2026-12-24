      *>--- conformance-case
      *> id: suite14_flag_02_move_occurs_depending
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4, GR-7.3.14.4-5,
      *>    2014-GR-7.3.11.3-5]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: suite14_flag_02_move_occurs_depending_control
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4d.2: "the data description entry for the
      *> operands includes a subordinate OCCURS"
      *> A group is moved to itself; it has a subordinate OCCURS
      *> DEPENDING clause whose data item is subordinate to the group
      *> too. The MOVE is flagged. The warning changes no result.
      *> The marked line is flagged. The control,
      *> suite14_flag_02_move_occurs_depending_control, is the same
      *> program without the directive: its marked line draws no flag.
      *> Fails if the compiler reports no diagnostic at the marked line
      *> that it does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WT768SJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9 VALUE 3.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 MOVE-TO-SAME-NAME ON
           MOVE ALL "A" TO T(1) T(2) T(3)
<<         MOVE G TO G
           DISPLAY T(1) T(2) T(3)
           STOP RUN.
