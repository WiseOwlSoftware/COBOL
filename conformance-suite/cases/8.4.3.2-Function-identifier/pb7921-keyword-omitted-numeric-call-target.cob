      *>--- conformance-case
      *> id: pb7921-keyword-omitted-numeric-call-target
      *> rules: [SR-8.4.3.2.3-2, SR-14.9.4.3-1, 2002-SR-14.8.4.2-1]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7921-keyword-omitted-in-every-position:
      *> a function-identifier without the word FUNCTION answers each
      *> position's own rule. ISO §2023:14.9.4.3 SR1 admits no
      *> numeric identifier-1 in CALL.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7921FZ.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION PB7921FZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7921KN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7921FZ.
       PROCEDURE DIVISION.
           CALL PB7921FZ()
           STOP RUN.
       END PROGRAM PB7921KN.
