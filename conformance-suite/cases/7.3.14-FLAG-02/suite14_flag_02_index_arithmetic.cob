      *>--- conformance-case
      *> id: suite14_flag_02_index_arithmetic
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: suite14_flag_02_index_arithmetic_control
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4 e), §2023:7.3.14.4 GR4 e): "An
      *> index-assignment or index-arithmetic format SET statement that
      *> specifies an index as the receiving field shall be flagged when
      *> checking for EC-RANGE-INDEX is enabled." The marked SET is of
      *> the index-arithmetic format; the SET before the directives is
      *> of the other one and is not marked. The warning changes no
      *> result: the index goes from 1 to 2, and the element is "B".
      *> Fails if only an index-assignment SET is flagged. The control,
      *> suite14_flag_02_index_arithmetic_control, is the same program
      *> without the FLAG-02 directive: its marked line draws no flag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14F2IXA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 EL PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO TB
           SET IX TO 1
       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON
       >>TURN EC-RANGE-INDEX CHECKING ON
<<         SET IX UP BY 1
           DISPLAY EL(IX)
           STOP RUN.
