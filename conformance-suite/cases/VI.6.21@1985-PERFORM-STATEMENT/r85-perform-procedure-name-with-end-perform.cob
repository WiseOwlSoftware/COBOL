      *>--- conformance-case
      *> id: r85-perform-procedure-name-with-end-perform
      *> rules: [1985-SR-VI.6.21.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.21.3 SR1: "If procedure-name-1 is omitted,
      *> imperative-statement-1 and the END-PERFORM phrase must be
      *> specified; if procedure-name-1 is specified,
      *> imperative-statement-1 and the END-PERFORM phrase must not be
      *> specified."
      *> PERFORM P1 names a procedure and is closed by END-PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PD.
       PROCEDURE DIVISION.
       M.
           PERFORM P1 2 TIMES
               DISPLAY "IN LINE"
           END-PERFORM.
           STOP RUN.
       P1.
           DISPLAY "P1".
