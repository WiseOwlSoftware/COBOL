      *>--- conformance-case
      *> id: pb7609-locale-identified-before-arguments
      *> rules: [GR-14.6.4-1, 2014-GR-14.6.4-1, GR-14.6.4-p1,
      *>    2014-GR-14.6.4-p1, 2002-GR-14.5.4-1, 2002-GR-14.5.4-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.6.4 (§2002:14.5.4): "The item identification
      *> steps that are applicable to that identifier are evaluated in
      *> the following order: 1) locale identification 2) function
      *> evaluation ...", and "If a step in the evaluation of an
      *> identifier requires evaluation of another identifier ... that
      *> evaluation is done in full before proceeding to the next
      *> step." LOCALE-DATE without locale-name-1 uses the current
      *> locale (§2002:15.41.3 RV1), which locale identification, step
      *> 1, identifies before step 2 evaluates the function and its
      *> argument FUNCTION SWLOC, which sets LC_TIME to locale L1.
      *> DERIVATION. LC_TIME is L2. A is LOCALE-DATE of 20021231 in
      *> L2. B is LOCALE-DATE (FUNCTION SWLOC): its locale is
      *> identified before SWLOC runs, so B = A. C is LOCALE-DATE of
      *> 20021231 after SWLOC has switched LC_TIME, so C is the date
      *> LOCALE-DATE gives with L1 as its argument. The dates
      *> themselves are the locales' and are not shown.
      *> WHY IT CAN FAIL. A function that reads the current locale
      *> after its arguments are evaluated formats B in L1, so B is
      *> not A: the harness promises two dates (kb/Work PB7609).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SWLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(8).
       PROCEDURE DIVISION RETURNING RES.
       SW-PARA.
           SET LOCALE LC_TIME TO L1
           MOVE "20021231" TO RES
           GOBACK.
       END FUNCTION SWLOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCIDARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       REPOSITORY.
           FUNCTION SWLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(40).
       01 B PIC X(40).
       01 C PIC X(40).
       01 D PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-DATE ("20021231") TO A
           MOVE FUNCTION LOCALE-DATE (FUNCTION SWLOC) TO B
           MOVE FUNCTION LOCALE-DATE ("20021231") TO C
           MOVE FUNCTION LOCALE-DATE ("20021231" L1) TO D
           IF A NOT = D DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           IF B = A
               DISPLAY "B IN THE LOCALE BEFORE THE ARGUMENT"
           ELSE
               DISPLAY "B IN THE LOCALE THE ARGUMENT SET"
           END-IF
           IF C = D
               DISPLAY "C IN THE LOCALE THE ARGUMENT SET"
           ELSE
               DISPLAY "C IN ANOTHER LOCALE"
           END-IF
           STOP RUN.
       END PROGRAM LOCIDARG.
