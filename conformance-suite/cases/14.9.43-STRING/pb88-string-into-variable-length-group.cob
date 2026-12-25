      *>--- conformance-case
      *> id: pb88-string-into-variable-length-group
      *> rules: [SR-14.9.43.3-11, SR-14.9.48.3-10,
      *>    2014-SR-14.9.39.2-11]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb88-string-into-variable-length-group-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> ISO 14.9.43.3 SR11: identifier-1, -2 or -3 "shall not specify a variable-length group" - a group with a
      *> DYNAMIC LENGTH elementary item subordinate to it (8.5.1.12). kb/Work PB88: unchecked before; COBOL1651.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRVLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 VA PIC X(2).
          05 VD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
<<         STRING "AB" DELIMITED SIZE INTO VG.
           DISPLAY "DONE".
           STOP RUN.
