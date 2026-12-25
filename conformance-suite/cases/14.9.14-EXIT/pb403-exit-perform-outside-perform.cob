      *>--- conformance-case
      *> id: pb403-exit-perform-outside-perform
      *> rules: [2002-SR-14.8.13.2-10, 2014-SR-14.9.13.2-10,
      *>    SR-14.9.14.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb403-exit-perform-outside-perform-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR8: "The EXIT PERFORM statement may be
      *> specified only in an inline or exception-checking PERFORM
      *> statement." (§2014:14.9.13.2 SR10, §2002:14.8.13.2 SR10: "only
      *> in an inline PERFORM statement".) This one stands in no
      *> PERFORM. The control puts it in an inline PERFORM. Fails if the
      *> marked line is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB403NEG1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
<<         EXIT PERFORM.
           DISPLAY "B".
           STOP RUN.
