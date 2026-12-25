      *>--- conformance-case
      *> id: g85_x22
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4,
      *>    1985-SR-IV.6.4.2.3.1-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows the statement and its place"}
      *> control: g85_x40
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.1.1 GR5: "An arithmetic statement (ADD, COMPUTE,
      *> DIVIDE, MULTIPLY, SUBTRACT) that specifies the ON SIZE ERROR or
      *> NOT ON SIZE ERROR phrase." is a conditional statement. An
      *> imperative statement "is a conditional statement that is
      *> delimited by its explicit scope terminator"
      *> (§1985:IV.6.4.2.3.1), and in an in-line PERFORM only
      *> imperative-statement-1 may stand (§1985:VI.6.21.2). The marked
      *> statement has the ON SIZE ERROR phrase and no END-ADD, so it is
      *> not an imperative statement. Fails if the ADD with the ON SIZE
      *> ERROR phrase is taken for one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
<<             ADD 1 TO N ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
