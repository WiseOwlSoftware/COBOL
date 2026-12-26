      *>--- conformance-case
      *> id: pb6018-missing-period-before-paragraph-85
      *> rules: [1985-SR-IV.7.3.3-p3, 1985-GR-IV.6.4.1.2-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows that the period is missing"}
      *> control: pb6018-missing-period-before-paragraph-85-control
      *>---
      *> §1985:IV.6.4.1.2 p3: "A sentence consists of one or more
      *> statements and is terminated by the separator period." No
      *> period ends the MOVE sentence. The marked line begins in area
      *> A, where "The paragraph header or paragraph-name starts"
      *> (§1985:IV.7.3.3 p2) and no sentence goes on, so P1 is the next
      *> paragraph-name and stands where the period is due.
      *> Fails if a paragraph-name in area A ends the sentence before
      *> it without a period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           MOVE "B" TO A
<<     P1.
           DISPLAY A.
           STOP RUN.
