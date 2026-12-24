      *>--- conformance-case
      *> id: pb6679-flag14-national-no-picture
      *> rules: [GR-7.3.15.4-4, SR-13.16.3-9]
      *> accept: {from: 2023}
      *> requires: [A.3-16]
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: pb6679-flag14-national-no-picture_control
      *> source-format: fixed
      *>---
      *> kb/Work PB6679 - §2023:7.3.15.4 GR4 k (cite.py --check: OK): "A figurative constant specified in the VALUE
      *> clause of a data item with no specified length shall be flagged." N is described by USAGE NATIONAL alone:
      *> the usage fixes no length, so §2023:13.16.3 SR8 requires a PICTURE "except as indicated in Syntax rule 9",
      *> and SR9 implies one from the VALUE literal (cite.py --check: OK). No PICTURE clause and no usage specifies
      *> its length, so N is flagged VALUE-FIG-CON-LENGTH (the warning, wiseowl/diagnostics). B is described by
      *> USAGE BINARY-LONG, a usage that fixes its length (SR8 forbids a PICTURE for it), and draws no warning
      *> (FlagPopulationTests counts them). N holds one national space: [ ].
      *> Fails if the VALUE clause of N is not flagged, or N does not
      *> hold the space.
      *> The marked line is flagged. The control,
      *> pb6679-flag14-national-no-picture_control, is the same program
      *> without the directive: its marked line draws no flag. Fails if
      *> the compiler reports no diagnostic at the marked line that it
      *> does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6679A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 VALUE-FIG-CON-LENGTH ON
<<     01 N USAGE NATIONAL VALUE SPACE.
       01 B USAGE BINARY-LONG VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = N" "
               DISPLAY "ONE NATIONAL SPACE"
           END-IF
           STOP RUN.
