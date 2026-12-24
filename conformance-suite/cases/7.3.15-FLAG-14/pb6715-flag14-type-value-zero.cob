      *>--- conformance-case
      *> id: pb6715-flag14-type-value-zero
      *> rules: [GR-7.3.15.4-4, GR-13.18.57.4-1]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: pb6715-flag14-type-value-zero_control
      *> source-format: fixed
      *>---
      *> kb/Work PB6715 - §2023:13.18.57.4 GR1 (cite.py --check: OK): "The effect of the TYPE clause is as though the
      *> data description identified by type-name-1 had been coded in place of the TYPE clause". So E, typed by the
      *> numeric-edited typedef NE-T, is "a numeric-edited data item that has a VALUE clause that specifies the
      *> figurative constant ZERO" (§2023:7.3.15.4 GR4, option l, cite.py --check: OK) and is flagged VALUE-ZERO
      *> (the warning, wiseowl/diagnostics), and it has the typedef's PICTURE, so it is no "data item with no
      *> specified length" (option k). The value is zero edited by ZZ9.99: two spaces, then 0.00.
      *> The marked line is flagged. The control,
      *> pb6715-flag14-type-value-zero_control, is the same program
      *> without the directive: its marked line draws no flag. Fails if
      *> the compiler reports no diagnostic at the marked line that it
      *> does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6715A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 VALUE-ZERO ON
       01 NE-T TYPEDEF PIC ZZ9.99.
       01 W.
<<        05 E TYPE NE-T VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" E "]"
           STOP RUN.
