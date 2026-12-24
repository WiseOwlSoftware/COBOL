      *>--- conformance-case
      *> id: suite14_flag_02_between_clauses_and_statements
      *> rules: [SR-7.3.14.3-1, 2014-SR-7.3.11.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.2 SR1: "The FLAG-02 directive may be specified
      *> only between clauses in divisions other than the procedure
      *> division and only between statements in the procedure
      *> division."
      *> The directive stands in each place the rule allows: between
      *> two clauses of one data description entry, between two
      *> entries, and between two statements, the statements of an IF
      *> among them. It changes no value: the output is that of the
      *> program without it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14F2PLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3)
       >>FLAG-02 ALL OFF
           VALUE "ONE".
       >>FLAG-02 MOVE-TO-SAME-NAME ON
       01 FILLER PIC X.
       01 B PIC X(3)
       >>FLAG-02 MOVE-TO-SAME-NAME OFF
           JUSTIFIED RIGHT
           VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
       >>FLAG-02 ALL OFF
           DISPLAY B
           IF A = "ONE"
               MOVE B TO A
       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX OFF
               DISPLAY A
           END-IF
       >>FLAG-02 ALL OFF
           STOP RUN.
