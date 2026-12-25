      *>--- conformance-case
      *> id: flag_14_all_value_editing_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." j: "A
      *> VALUE clause for a numeric-edited data item that does not
      *> contain any editing symbols and is specified as a literal
      *> shall be flagged."
      *> The literal is edited as the picture says. The directive is
      *> the same: the control of flag_14_all_value_editing, which
      *> fails when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF18C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 ALL ON
<<     01 E PIC ZZ9.99 VALUE "  7.00".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
