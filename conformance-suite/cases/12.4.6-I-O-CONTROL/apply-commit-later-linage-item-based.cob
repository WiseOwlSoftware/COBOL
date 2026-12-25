      *>--- conformance-case
      *> id: apply-commit-later-linage-item-based
      *> rules: [SR-12.4.6.3.3-10]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: apply-commit-later-linage-item-based-control
      *> requires: [A.3-6, A.4.3, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.3 SR10: "No data items referenced by the FILE
      *> STATUS clause, the LINAGE clause, the RECORD clause, or
      *> separately specified in the APPLY COMMIT clause shall be
      *> subject to a BASED clause." W-LINES, the first item of the
      *> LINAGE clause of F, has no BASED clause. W-BOTTOM, the item of
      *> its LINES AT BOTTOM phrase, has one.
      *> Fails if only the size of the page body is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420acbf.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
<<         APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS W-LINES LINES LINES AT BOTTOM W-BOTTOM.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-LINES PIC 99 VALUE 20.
       01  W-BOTTOM PIC 99 BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
