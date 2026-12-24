      *>--- conformance-case
      *> id: r85-perform-in-line-without-statement
      *> rules: [1985-SR-VI.6.21.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.21.3 SR1: "If procedure-name-1 is omitted,
      *> imperative-statement-1 and the END-PERFORM phrase must be
      *> specified; if procedure-name-1 is specified,
      *> imperative-statement-1 and the END-PERFORM phrase must not be
      *> specified."
      *> The PERFORM names no procedure and holds no statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PE.
       PROCEDURE DIVISION.
       M.
           PERFORM 2 TIMES
           END-PERFORM.
           STOP RUN.
