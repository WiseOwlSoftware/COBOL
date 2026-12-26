      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-13-2
      *> rules: [2014-SR-13.18.63.2-13, 2002-SR-13.16.61.2-12,
      *>    SR-13.18.63.3-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_63_2-13-2-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR14 (§2014:13.18.63.2 SR13, §2002:13.16.61.2
      *> SR12): "If a VALUE clause is specified at the group level,
      *> subordinate items within that group shall not be described with
      *> a JUSTIFIED or SYNCHRONIZED clause, and all data items
      *> subordinate to an alphanumeric group item shall be explicitly
      *> or implicitly described with usage DISPLAY." Only the last
      *> part speaks of alphanumeric groups. G is a national group, and
      *> A, subordinate to it, has the JUSTIFIED clause. Fails if the
      *> rule is applied to alphanumeric groups alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4313B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL VALUE N"AB".
<<         05  A PIC N(2) JUSTIFIED.
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = N"AB" DISPLAY "AB" ELSE DISPLAY "NOT AB" END-IF
           STOP RUN.
