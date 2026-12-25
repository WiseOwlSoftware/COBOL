      *>--- conformance-case
      *> id: flag_02_move_to_another_occurrence_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 d (§2014:7.3.11.3 GR4 d): "A MOVE statement
      *> shall be flagged when the sending and receiving operands are
      *> described by the same data description entry" and the operands
      *> are of category alphanumeric-edited.
      *> The only receiving operand has an entry of its own. The
      *> directive is the same: the control of
      *> flag_02_move_to_another_occurrence, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F02MX5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 TE PIC XX/XX OCCURS 2.
       01 X5 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO TE(1)
       >>FLAG-02 MOVE-TO-SAME-NAME ON
<<         MOVE TE(1) TO X5
           DISPLAY X5
           STOP RUN.
