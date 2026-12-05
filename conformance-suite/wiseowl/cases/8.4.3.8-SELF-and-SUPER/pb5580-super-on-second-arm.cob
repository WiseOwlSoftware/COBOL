      *>--- conformance-case
      *> id: pb5580-super-on-second-arm
      *> rules: [GR-8.4.3.8.4-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5580 (review R1-1; decision
      *> 2026-12-05-decision-super-runtime-class, docs/OO_DESIGN.md):
      *> P58ED INHERITS FROM P58EB P58EC; both inherit P58EA, and all
      *> three define M. In P58EC's M, an unqualified SUPER "M" in an
      *> object of P58EC selects P58EA's M. In an object of P58ED, the
      *> search is based on the methods of the runtime class P58ED and
      *> ignores P58EC and its subclass P58ED (2023 8.4.3.8.4 GR3), so
      *> over P58ED's lineage P58ED P58EB P58EA P58EC it selects
      *> P58EB's M. The answer depends on the runtime class, which a
      *> SUPER call does not yet dispatch on: refused COBOL8991 at
      *> P58ED, never run with P58EA's M.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58EA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS P58EA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58EB INHERITS FROM P58EA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58EA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "B-M".
       END METHOD M.
       END OBJECT.
       END CLASS P58EB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58EC INHERITS FROM P58EA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58EA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-M".
           INVOKE SUPER "M".
       END METHOD M.
       END OBJECT.
       END CLASS P58EC.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58ED INHERITS FROM P58EB P58EC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58EB
           CLASS P58EC.
       END CLASS P58ED.
