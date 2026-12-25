      *>--- conformance-case
      *> id: g85_x07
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
      *> (§1985:VI.6.21.2). The marked statement has no END-RETURN, so
      *> it is not an imperative statement. Fails if it is taken for
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WK ASSIGN TO "G85X07W".
       DATA DIVISION.
       FILE SECTION.
       SD  WK.
       01  WREC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           SORT WK ON ASCENDING KEY WREC
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           STOP RUN.
       IN-SEC SECTION.
       I0.
           MOVE "AAAA" TO WREC.
           RELEASE WREC.
       OUT-SEC SECTION.
       O0.
           PERFORM
<<             RETURN WK AT END DISPLAY "A"
           END-PERFORM.
