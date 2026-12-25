      *>--- conformance-case
      *> id: linage-counter-of-a-local-file-85
      *> rules: [1985-GR-X.4.2.4-1]
      *> flag: {kind: syntax, at: [85], why: "A local name
      *>    of the containing program is no name of the contained one,
      *>    which the source text shows"}
      *> control: linage-counter-of-a-local-file-85-control
      *> source-format: fixed
      *>---
      *> §1985:X.4.2.4 GR1: "If the file description entry for a
      *> sequential file contains the LINAGE clause and the GLOBAL
      *> clause, the special register LINAGE-COUNTER is a global name."
      *> The entry of F has no GLOBAL clause, so the register is a local
      *> name of the outer program, and the contained program, which has
      *> no file, cannot refer to it. A compiler that lets every
      *> contained program see the register accepts the marked
      *> statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609LCO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M609LCO.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS 10 LINES.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           CALL "M609LCI".
           CLOSE F.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609LCI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE LINAGE-COUNTER TO N.
           DISPLAY "COUNTER " N.
           EXIT PROGRAM.
       END PROGRAM M609LCI.
       END PROGRAM M609LCO.
