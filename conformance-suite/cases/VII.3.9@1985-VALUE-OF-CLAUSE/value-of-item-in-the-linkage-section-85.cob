      *>--- conformance-case
      *> id: value-of-item-in-the-linkage-section-85
      *> rules: [1985-SR-VII.3.9.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: value-of-item-in-the-linkage-section-85-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.9.3 SR2: "Data-name-1 must be in the
      *> Working-Storage Section." L-ID is an item of the Linkage
      *> Section and an operand of the USING phrase. Fails if only an
      *> item of the File Section is refused, as for FILE STATUS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203VOLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m12vofl.dat".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 VALUE OF SUITE-LABEL-ITEM-2 IS L-ID.
       01  F1-REC PIC X(9).
       WORKING-STORAGE SECTION.
       01  W-ID PIC X(9) VALUE "FILE3".
       LINKAGE SECTION.
       01  L-ID PIC X(9).
       PROCEDURE DIVISION USING L-ID.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
