      *>--- conformance-case
      *> id: locale_stays_with_the_run_unit
      *> rules: [GR-14.6.11-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.11 5): "If a locale was in use in the run unit, the
      *> implementor specifies whether the locale is reset to the
      *> locale in effect when the run unit was activated." WiseOwl
      *> COBOL's determination (docs/CONFORMANCE.md DOC-A.1-168):
      *> always, because a SET LOCALE changes only the state of its own
      *> run unit. The program switches LC_TIME and ends with the
      *> switched locale in use. That the next run unit starts from the
      *> locale of the process is read by the test
      *> RunUnitStateDriftTests.EveryMember_IsFreshInTheNextRunUnit,
      *> because one program cannot start a second run unit. The row is
      *> ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCEND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS "en-US"
           LOCALE L2 IS "de-DE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D        PIC X(8) VALUE "20021231".
       01  IN-L2    PIC X(40).
       01  CUR      PIC X(40).
       PROCEDURE DIVISION.
       M1.
           SET LOCALE LC_TIME TO L1
           MOVE FUNCTION LOCALE-DATE(D L2) TO IN-L2
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-DATE(D) TO CUR
           IF CUR = IN-L2 DISPLAY "ENDS IN L2"
           ELSE DISPLAY "ENDS IN ANOTHER LOCALE" END-IF
           STOP RUN.
