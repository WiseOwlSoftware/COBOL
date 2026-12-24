*>--- conformance-case
*> id: pb9142-same-as-sign-of-group-binary-item
*> rules: [GR-13.18.49.4-5, 2014-GR-13.18.49.3-5, SR-13.18.52.3-2, 2014-SR-13.18.52.2-2]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.49.4 GR5 (2002: 13.16.47.3, 2014: 13.18.49.3): "If an
      *> alphanumeric group item, national group item, or strongly-typed
      *> group item to which data-name-1 is subordinate contains a SIGN
      *> clause, the effect is as though that SIGN clause had been
      *> specified for the subject of the entry."
      *> ISO 13.18.52.3 SR2 (2002: 13.16.50.2, 2014: 13.18.52.2): "The
      *> usage of an elementary item for which the SIGN clause is
      *> specified shall be display or national." E conforms: the clause is
      *> its group's. S has the clause and the usage COMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9142S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G SIGN IS LEADING SEPARATE CHARACTER.
          05 E PIC S9(3) USAGE COMP.
       01 S SAME AS E.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHABLE"
           STOP RUN.
