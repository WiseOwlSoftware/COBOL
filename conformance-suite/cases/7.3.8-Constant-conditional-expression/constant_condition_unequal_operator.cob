      *>--- conformance-case
      *> id: constant_condition_unequal_operator
      *> rules: [SR-7.3.8.2-1, 2014-SR-7.3.7.1-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 (§2014:7.3.7.1 SR1): of literals that are not
      *> numeric, the relational operator may be "IS <>" or "IS =". The
      *> word IS is optional.
      *> Each directive has a true and a false form. Fails if the
      *> operator is refused or taken for another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCENEQ.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF "a" IS <> "A"
           DISPLAY "1 UNEQUAL"
       >>ELSE
           DISPLAY "1 EQUAL"
       >>END-IF
       >>IF "a" <> "a"
           DISPLAY "2 UNEQUAL"
       >>ELSE
           DISPLAY "2 EQUAL"
       >>END-IF
       >>IF "a" IS = "a"
           DISPLAY "3 EQUAL"
       >>ELSE
           DISPLAY "3 UNEQUAL"
       >>END-IF
       >>IF "a" IS = "b"
           DISPLAY "4 EQUAL"
       >>ELSE
           DISPLAY "4 UNEQUAL"
       >>END-IF
           STOP RUN.
