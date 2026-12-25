      *>--- conformance-case
      *> id: r85-abbreviated-relation-after-a-new-subject
      *> rules: [1985-GR-VI.6.3.3-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.3 p3: "This insertion of an omitted subject
      *> and/or relational operator terminates once a complete simple
      *> condition is encountered within a complex condition." The
      *> subject and the operator of that condition are then the last
      *> stated ones.
      *> A is 5, B is 9 and D is 2. E1: A > B OR D = 1 OR 5 asks for D
      *> = 5: false (A = 5 would be true). E2: A > B OR D = 1 OR 2 asks
      *> for D = 2: true (A = 2 would be false). E3: D = 9 OR A < 3 OR
      *> 8 asks for A < 8: true (A = 8 and D = 8 would be false).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ABBN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  B PIC 9 VALUE 9.
       01  D PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF A > B OR D = 1 OR 5 DISPLAY "E1 T" ELSE DISPLAY "E1 F".
           IF A > B OR D = 1 OR 2 DISPLAY "E2 T" ELSE DISPLAY "E2 F".
           IF D = 9 OR A < 3 OR 8 DISPLAY "E3 T" ELSE DISPLAY "E3 F".
           STOP RUN.
