      *>--- conformance-case
      *> id: flag_02_all_move_edited_one_entry
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_all_move_edited_one_entry_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." d: "A MOVE statement shall be flagged when the
      *> sending and receiving operands are described by the same data
      *> description entry", and "the operands are of category
      *> alphanumeric-edited", or a table with a DEPENDING phrase is
      *> subordinate to the entry with its data item.
      *> One entry describes both operands. The control,
      *> flag_02_all_move_edited_one_entry_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 AE PIC XX/XX.
       01 AF PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO A
           MOVE "ABCD" TO AE
           MOVE "ABCD" TO AF
       >>FLAG-02 ALL ON
<<         MOVE AE TO AE
           DISPLAY "END"
           STOP RUN.
