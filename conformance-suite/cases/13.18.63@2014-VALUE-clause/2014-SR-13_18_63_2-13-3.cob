      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-13-3
      *> rules: [SR-13.18.63.3-14, 2014-SR-13.18.63.2-13,
      *>    2002-SR-13.16.61.2-12]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the
      *>    VALUE clause of G, the USAGE clause of H and the item A
      *>    that takes the usage"}
      *> control: 2014-SR-13_18_63_2-13-3-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR13 (§2002:13.16.61.2 SR12 and
      *> §2023:13.18.63.3 SR14 say the same): "If a VALUE clause is
      *> specified at the group level, subordinate items within that
      *> group shall not be described with a JUSTIFIED or SYNCHRONIZED
      *> clause, and all data items subordinate to an alphanumeric
      *> group item shall be explicitly or implicitly described with
      *> usage DISPLAY."
      *> A has no USAGE clause; the one of H, a group within G, makes
      *> it computational. Fails if only a USAGE clause in the entry of
      *> the elementary item is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4313C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 G VALUE "1".
<<        05 H USAGE COMPUTATIONAL.
<<           10 A PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
