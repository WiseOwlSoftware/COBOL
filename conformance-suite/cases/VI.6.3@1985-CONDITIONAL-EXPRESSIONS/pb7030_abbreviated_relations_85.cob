      *>--- conformance-case
      *> id: pb7030_abbreviated_relations_85
      *> rules: [1985-GR-VI.6.3.3-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.3 p3 - an omitted subject and an omitted
      *> relational operator in a sequence of relation conditions are
      *> as if the last stated subject and relational operator were
      *> inserted, the result complying with table 1, and the insertion
      *> ends at a complete simple condition. With A 5, B 3, C 9, D 1:
      *> L1 A > B AND < C is A > B AND A < C: true. L2 A > B AND C is
      *> A > B AND A > C: false. L3 A = 1 OR 5 OR 7 is three
      *> comparisons with A, the second true: true. L4 A > B AND NOT < C
      *> is A > B AND A NOT < C (§1985:VI.6.3.3 GRL2.1: the NOT before
      *> a relational operator is part of it): false. L5 A > B AND C OR D = 1: the
      *> insertion stops at the complete condition D = 1, which is true
      *> with the AND part false: true. L6 A > B AND < C AND D = 2: the
      *> last operand D = 2 is complete, false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030E1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  B PIC 9 VALUE 3.
       01  C PIC 9 VALUE 9.
       01  D PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF A > B AND < C DISPLAY "L1 TRUE" ELSE DISPLAY "L1 FALSE".
           IF A > B AND C DISPLAY "L2 TRUE" ELSE DISPLAY "L2 FALSE".
           IF A = 1 OR 5 OR 7 DISPLAY "L3 TRUE" ELSE DISPLAY "L3 FALSE".
           IF A > B AND NOT < C DISPLAY "L4 TRUE"
              ELSE DISPLAY "L4 FALSE".
           IF A > B AND C OR D = 1 DISPLAY "L5 TRUE"
              ELSE DISPLAY "L5 FALSE".
           IF A > B AND < C AND D = 2 DISPLAY "L6 TRUE"
              ELSE DISPLAY "L6 FALSE".
           STOP RUN.
