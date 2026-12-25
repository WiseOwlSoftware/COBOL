      *>--- conformance-case
      *> id: suite14_flag_02_index_arithmetic_control
      *> rules: [GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not specified,
      *> the default for all options is off." The control of
      *> suite14_flag_02_index_arithmetic: the same program without the
      *> directive. That test fails when the marked line is flagged here
      *> too. Fails if the program is not accepted or prints another
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14F2IXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 EL PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO TB
           SET IX TO 1
       >>TURN EC-RANGE-INDEX CHECKING ON
<<         SET IX UP BY 1
           DISPLAY EL(IX)
           STOP RUN.
