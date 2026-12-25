      *>--- conformance-case
      *> id: flag_02_all_move_edited_one_entry_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." d: "A MOVE statement shall be flagged when the
      *> sending and receiving operands are described by the same data
      *> description entry", and "the operands are of category
      *> alphanumeric-edited", or a table with a DEPENDING phrase is
      *> subordinate to the entry with its data item.
      *> Two entries of the same description describe the operands. The
      *> directive is the same: the control of
      *> flag_02_all_move_edited_one_entry, which fails when the marked
      *> line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF04C.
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
<<         MOVE AE TO AF
           DISPLAY "END"
           STOP RUN.
