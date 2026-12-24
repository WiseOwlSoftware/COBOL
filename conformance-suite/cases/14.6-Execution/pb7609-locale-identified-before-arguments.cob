      *>--- conformance-case
      *> id: pb7609-locale-identified-before-arguments
      *> rules: [GR-14.6.4-1, 2014-GR-14.6.4-1, GR-14.6.4-p1,
      *>    2014-GR-14.6.4-p1]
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
      *> argument FUNCTION SWLOC, which sets LC_TIME to de-DE.
      *> DERIVATION. LC_TIME is en-US. A is LOCALE-DATE of 20021231 in
      *> en-US. B is LOCALE-DATE (FUNCTION SWLOC): its locale is
      *> identified before SWLOC runs, so B = A. C is LOCALE-DATE of
      *> 20021231 after SWLOC has switched LC_TIME, in de-DE, so C is
      *> not A (the control: the switch took effect).
      *> WHY IT CAN FAIL. A function that reads the current locale
      *> after its arguments are evaluated formats B in de-DE, so B is
      *> not A (kb/Work PB7609).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SWLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE DE-LOC IS "de-DE".
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(8).
       PROCEDURE DIVISION RETURNING RES.
       SW-PARA.
           SET LOCALE LC_TIME TO DE-LOC
           MOVE "20021231" TO RES
           GOBACK.
       END FUNCTION SWLOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCIDARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE EN-LOC IS "en-US".
       REPOSITORY.
           FUNCTION SWLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(40).
       01 B PIC X(40).
       01 C PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_TIME TO EN-LOC
           MOVE FUNCTION LOCALE-DATE ("20021231") TO A
           MOVE FUNCTION LOCALE-DATE (FUNCTION SWLOC) TO B
           MOVE FUNCTION LOCALE-DATE ("20021231") TO C
           IF B = A
               DISPLAY "B IN THE LOCALE BEFORE THE ARGUMENT"
           ELSE
               DISPLAY "B IN THE LOCALE THE ARGUMENT SET"
           END-IF
           IF C = A
               DISPLAY "C IN THE LOCALE BEFORE THE ARGUMENT"
           ELSE
               DISPLAY "C IN THE LOCALE THE ARGUMENT SET"
           END-IF
           STOP RUN.
       END PROGRAM LOCIDARG.
