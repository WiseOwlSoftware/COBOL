      *>--- conformance-case
      *> id: g2-exit-raising-last-program-outside-decl
      *> rules: [2002-SR-14.8.13.2-6, 2014-SR-14.9.13.2-6]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2-exit-raising-last-program-outside-decl-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR6 (§2002:14.8.13.2 SR6): "The LAST phrase may
      *> be specified only in a declarative procedure." The control
      *> holds the same statement in a declarative procedure. Fails if
      *> EXIT PROGRAM with LAST outside one is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN61.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X".
<<         EXIT PROGRAM RAISING LAST EXCEPTION.
       END PROGRAM G2EXN61.
