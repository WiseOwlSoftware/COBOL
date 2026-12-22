      *>--- conformance-case
      *> id: pb7925-linage-counter-call-target
      *> rules: [GR-8.4.3.14.4-1, SR-14.9.4.3-1]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7925-linage-counter-several-receivers.
      *> ISO §2023:14.9.4.3 SR1 asks an alphanumeric, national or
      *> program-pointer data item as the target of CALL
      *> (§1985:X.5.2.3 SR2: an alphanumeric data item), and
      *> LINAGE-COUNTER is of class and category numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7925PB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "PB7925PB".
       DATA DIVISION.
       FILE SECTION.
       FD  LF LINAGE IS 10 LINES.
       01  LREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-1.
           OPEN OUTPUT LF.
           CALL LINAGE-COUNTER.
           CLOSE LF.
           STOP RUN.
