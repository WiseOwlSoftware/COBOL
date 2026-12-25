      *>--- conformance-case
      *> id: exit-perform-cycle-in-an-out-of-line-perform
      *> rules: [2002-SR-14.8.13.2-10, 2014-SR-14.9.13.2-10,
      *>    SR-14.9.14.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-perform-cycle-in-an-out-of-line-perform-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR8: "The EXIT PERFORM statement may be
      *> specified only in an inline or exception-checking PERFORM
      *> statement." (§2014:14.9.13.2 SR10, §2002:14.8.13.2 SR10: "only
      *> in an inline PERFORM statement".) P1 is the range of a PERFORM
      *> that is not inline. The control has the statement in an inline
      *> PERFORM of P1. Fails if any PERFORM that reaches the statement
      *> makes it legal, or if CYCLE is not looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPCOOL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 3 TIMES.
           STOP RUN.
       P1.
           DISPLAY "A".
<<         EXIT PERFORM CYCLE.
