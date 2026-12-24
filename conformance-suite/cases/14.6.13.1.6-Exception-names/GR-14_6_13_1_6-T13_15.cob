      *>--- conformance-case
      *> id: GR-14_6_13_1_6-T13_15
      *> rules: [GR-14.6.13.1.6-T13.15, GR-14.6.13.1.6-T13.17,
      *>     GR-14.6.13.1.6-T13.16, GR-14.6.13.1.6-T13.29]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6 Table 13: "EC-CONTINUE | | CONTINUE
      *> statement exception" and "EC-CONTINUE-LESS-THAN-ZERO | NF |
      *> The arithmetic expression in the AFTER phrase of the CONTINUE
      *> statement is less than zero". The level-2 name turns the
      *> checking on and selects the declarative; the condition is
      *> nonfatal, so the next statement runs.
      *> The implementor-defined names EC-CONTINUE-IMP and
      *> EC-EXTERNAL-IMP are exception-names: TURN and USE take them.
      *> Fails if the condition is not raised, is raised under another
      *> name, or is fatal (AFTER is missing).
       >>TURN EC-CONTINUE CHECKING ON
       >>TURN EC-CONTINUE-IMP EC-EXTERNAL-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9 VALUE -1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       X SECTION.
           USE AFTER EXCEPTION CONDITION EC-CONTINUE-IMP
               EC-EXTERNAL-IMP.
       X1.
           DISPLAY "IMPLEMENTOR".
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-CONTINUE.
       D1.
           DISPLAY "H " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       M SECTION.
       M1.
           CONTINUE AFTER N SECONDS.
           DISPLAY "AFTER".
           STOP RUN.
