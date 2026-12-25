      *>--- conformance-case
      *> id: g85_x33
      *> rules: [1985-GR-IV.6.4.2.1.1-7, 1985-GR-IV.6.4.2.1.1.1-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows the statement and its place"}
      *> control: g85_x41
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.1.1 GR7: "A STRING or UNSTRING statement that
      *> specifies the ON OVERFLOW or NOT ON OVERFLOW phrase." is a
      *> conditional statement. An imperative statement "is a
      *> conditional statement that is delimited by its explicit scope
      *> terminator" (§1985:IV.6.4.2.3.1), and in an in-line PERFORM
      *> only imperative-statement-1 may stand (§1985:VI.6.21.2). The
      *> marked statement has the NOT ON OVERFLOW phrase and no
      *> END-STRING, so it is not an imperative statement. Fails if the
      *> STRING with the NOT ON OVERFLOW phrase is taken for one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X33.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC X(4) VALUE "ABCD".
       01  S2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
<<             STRING S1 DELIMITED BY SIZE INTO S2
                   NOT ON OVERFLOW DISPLAY "O"
           END-PERFORM.
           STOP RUN.
