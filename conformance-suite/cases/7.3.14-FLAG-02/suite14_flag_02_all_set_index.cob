      *>--- conformance-case
      *> id: suite14_flag_02_all_set_index
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4a: "ALL: All of the options apply."
      *> ALL applies every option, here RANGE-EXCEPTION-FOR-INDEX. The
      *> warning changes no result.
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
           SET IX TO 2
           DISPLAY E(IX)
           STOP RUN.
