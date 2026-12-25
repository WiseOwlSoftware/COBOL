      *>--- conformance-case
      *> id: flag_02_move_to_another_occurrence
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_move_to_another_occurrence_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 d (§2014:7.3.11.3 GR4 d): "A MOVE statement
      *> shall be flagged when the sending and receiving operands are
      *> described by the same data description entry" and the operands
      *> are of category alphanumeric-edited.
      *> The second receiving operand is another occurrence of the
      *> sending one: one entry describes both. The control,
      *> flag_02_move_to_another_occurrence_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that compares the
      *> identifiers with their subscripts, or the first receiving
      *> operand alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F02MOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 TE PIC XX/XX OCCURS 2.
       01 X5 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO TE(1)
       >>FLAG-02 MOVE-TO-SAME-NAME ON
<<         MOVE TE(1) TO X5 TE(2)
           DISPLAY X5
           STOP RUN.
