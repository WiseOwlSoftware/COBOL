      *>--- conformance-case
      *> id: pb5580-super-through-copy
      *> rules: [GR-8.4.3.8.4-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5580 (decision 2026-12-03, docs/OO_DESIGN.md): P58SC
      *> INHERITS FROM P58SA P58SB and both define M1. Method resolution
      *> binds P58SA's M1 (2002 9.3.5 item 2, left to right), so the
      *> copy of P58SB that P58SC carries omits its M1, and
      *> "P58SB OF SUPER" (8.4.2.8.3 GR4: only the methods of P58SB)
      *> has no emitted method to reach: refused COBOL8991.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58SA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "A-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58SA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "B-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58SB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SC INHERITS FROM P58SA P58SB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58SA
           CLASS P58SB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GO-B.
       PROCEDURE DIVISION.
           INVOKE P58SB OF SUPER "M1".
       END METHOD GO-B.
       END OBJECT.
       END CLASS P58SC.
