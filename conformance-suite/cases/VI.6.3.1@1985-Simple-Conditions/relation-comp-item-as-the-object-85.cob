      *>--- conformance-case
      *> id: relation-comp-item-as-the-object-85
      *> rules: [1985-SR-VI.6.3.1.1-p1, 1985-GR-VI.6.3.1.1.2-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: relation-comp-item-as-the-object-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1: "However, for all other comparisons, the
      *> operands must have the same usage." §1985:VI.6.3.1.1.2:
      *> "Numeric and nonnumeric operands may be compared only when
      *> their usage is the same." The subject AX is alphanumeric and
      *> DISPLAY, the object NC is COMP. Fails if only the usage of the
      *> subject is examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC PIC 99 COMP VALUE 12.
       01  ND PIC 99 VALUE 12.
       01  AX PIC XX VALUE "12".
       PROCEDURE DIVISION.
       P1.
<<         IF AX = NC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
