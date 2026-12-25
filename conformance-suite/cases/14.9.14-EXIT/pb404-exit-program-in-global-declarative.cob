      *>--- conformance-case
      *> id: pb404-exit-program-in-global-declarative
      *> rules: [1985-SR-X.5.4.3-2, 2002-SR-14.8.13.2-2,
      *>    2014-SR-14.9.13.2-2, SR-14.9.14.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb404-exit-program-in-global-declarative-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR2 (§2014:14.9.13.2 SR2, §2002:14.8.13.2 SR2,
      *> §1985:X.5.4.3 SR2): the EXIT statement shall not be specified
      *> in a declarative procedure whose USE statement has the GLOBAL
      *> phrase. The control is the same program without GLOBAL. Fails
      *> if EXIT PROGRAM on the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB404.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-PARA.
<<         EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
