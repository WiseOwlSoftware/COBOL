      *>--- conformance-case
      *> id: pb5924-rel-usage-comp-alnum-85
      *> rules: [1985-SR-VI.6.3.1.1-p1, 1985-GR-VI.6.3.1.1.2-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: pb5924-rel-usage-comp-alnum-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1: "Comparison of two numeric operands is
      *> permitted regardless of the formats specified in their
      *> respective USAGE clauses. However, for all other comparisons,
      *> the operands must have the same usage." §1985:VI.6.3.1.1.2:
      *> "Numeric and nonnumeric operands may be compared only when
      *> their usage is the same."
      *> NC is COMP and the alphanumeric item AX is DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC PIC 99 COMP VALUE 12.
       01  ND PIC 99 VALUE 12.
       01  AX PIC XX VALUE "12".
       PROCEDURE DIVISION.
       P1.
<<         IF NC = AX DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
