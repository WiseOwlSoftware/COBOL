      *>--- conformance-case
      *> id: suite14_flag_02_all_set_index
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: 2014-GR-7_3_11_3-1-range-index_control
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4a: "ALL: All of the options apply."
      *> ALL applies every option, here RANGE-EXCEPTION-FOR-INDEX. The
      *> warning changes no result.
      *> The marked line is flagged. The control,
      *> 2014-GR-7_3_11_3-1-range-index_control, is the same program
      *> but for its names and the directive, which it does not have:
      *> its marked line draws no flag. Fails if the compiler reports
      *> no diagnostic at the marked line that it does not report for
      *> the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1XDJKHZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 E PIC X OCCURS 3 INDEXED BY IX VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 ALL ON
       >>TURN EC-RANGE-INDEX CHECKING ON
<<         SET IX TO 2
           DISPLAY E(IX)
           STOP RUN.
