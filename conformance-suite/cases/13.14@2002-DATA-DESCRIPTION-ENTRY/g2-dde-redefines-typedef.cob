      *>--- conformance-case
      *> id: g2-dde-redefines-typedef
      *> rules: [2002-SR-13.14.2-3, 2014-SR-13.16.2-3, SR-13.16.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-dde-redefines-typedef-ok
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR3 - "The REDEFINES clause shall not be
      *> specified in the same data description entry as the TYPEDEF or
      *> BASED clause."
      *> Leg: the TYPEDEF leg, a working-storage level 1 entry B written
      *> REDEFINES A IS TYPEDEF. The BASED leg is
      *> g2-dde-redefines-based. Accepting the entry fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
<<     01  B REDEFINES A IS TYPEDEF PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY A
           STOP RUN.
