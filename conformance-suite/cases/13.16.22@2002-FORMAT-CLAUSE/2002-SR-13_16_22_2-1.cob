      *>--- conformance-case
      *> id: 2002-SR-13_16_22_2-1
      *> rules: [2002-SR-13.16.22.2-1, 2014-SR-13.4.4.2-5,
      *>    2014-SR-13.18.24.2-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:13.16.22.2 SR1 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR1: more than one record description entry with
      *> FORMAT → each shall contain a SELECT WHEN clause; the test
      *> meets this form, but its read-back output is not portable; what
      *> the text leaves to the implementor, which this test does not
      *> show: GR10: "The implementor shall specify the representation
      *> produced"; GR11: restored "except for exclusions specified by
      *> the implementor". What a READ returns is left open. DISPLAY
      *> R2-NUM also shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 FORMAT CHARACTER DATA
           RECORD CONTAINS 6 TO 8 CHARACTERS.
       01  REC-ONE SELECT WHEN TYPE-A.
           05 R1-TYPE PIC X.
              88 TYPE-A VALUE "A".
           05 R1-DATA PIC X(5).
       01  REC-TWO SELECT WHEN OTHER.
           05 R2-TYPE PIC X.
           05 R2-NUM  PIC 9(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A" TO R1-TYPE
           MOVE "HELLO" TO R1-DATA
           WRITE REC-ONE
           MOVE "B" TO R2-TYPE
           MOVE 42 TO R2-NUM
           WRITE REC-TWO
           CLOSE F1
           DISPLAY "WRITTEN"
           STOP RUN.
