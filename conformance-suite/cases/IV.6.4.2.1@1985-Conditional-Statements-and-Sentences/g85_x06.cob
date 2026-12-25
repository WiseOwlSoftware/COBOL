      *>--- conformance-case
      *> id: g85_x06
      *> rules: [1985-GR-IV.6.4.2.1.1-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows the statement and its place"}
      *> control: g85_x36
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.1.1 GR1: "An EVALUATE, IF, SEARCH, or RETURN
      *> statement." is a conditional statement. An imperative statement
      *> "is a conditional statement that is delimited by its explicit
      *> scope terminator" (§1985:IV.6.4.2.3.1), and in an in-line
      *> PERFORM only imperative-statement-1 may stand
      *> (§1985:VI.6.21.2). The marked statement has no END-SEARCH, so
      *> it is not an imperative statement. Fails if it is taken for
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  TE PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           SET IX TO 1.
           PERFORM
<<             SEARCH TE AT END DISPLAY "A"
                   WHEN TE (IX) = "Y" DISPLAY "Y"
           END-PERFORM.
           STOP RUN.
