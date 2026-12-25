      *>--- conformance-case
      *> id: pb9186-negative-constant-as-set-capacity-up-by
      *> rules: [SR-14.9.39.3-30, 2014-SR-14.9.35.2-30]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb9186-negative-constant-as-set-capacity-up-by-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR30 (§2014:14.9.35.2 SR30): "Integer-1 shall be nonnegative", in SET UP BY as in SET TO. K stands for the
      *> literal -1, "as if literal-1 ... were written where constant-name-1 is written" (§2023:13.10.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9186U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS -1.
       01 T.
          05 E PIC 9 OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET C UP BY K
           DISPLAY "DONE"
           STOP RUN.
