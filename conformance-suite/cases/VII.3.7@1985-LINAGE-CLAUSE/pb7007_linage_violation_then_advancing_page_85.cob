      *>--- conformance-case
      *> id: pb7007_linage_violation_then_advancing_page_85
      *> rules: [1985-GR-VII.1.3.5-5, 1985-GR-VII.3.7.4-7]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7007 - what follows a WRITE ADVANCING PAGE that found
      *> a LINAGE operand at zero, at 1985.
      *> §1985:VII.3.7.4 GR2 (cite.py: OK): "The value must be greater
      *> than zero", so W-N = 0 violates it and the WRITE that finds it
      *> is unsuccessful with the implementor's 9x
      *> (docs/conformance/7/DOC-A.1-110.md: 90; §1985:VII.1.3.5 p3,
      *> cite.py: OK).
      *> §1985:VII.3.7.4 GR7b (cite.py: OK): the values of the data
      *> items, at the time a WRITE with ADVANCING PAGE "is executed",
      *> specify the sections of the next logical page, and the text
      *> has no continuation of a violation, so a WRITE ADVANCING PAGE
      *> made after W-N is 5 again starts a logical page: LINAGE-COUNTER
      *> is reset to one (GR9 c 1: "automatically reset to one",
      *> cite.py: OK) and the next plain WRITE adds one (GR9 c 3).
      *> A WRITE that is not ADVANCING PAGE has no logical page to
      *> write on after the violation and is the same 9x.
      *> Derivation: O1 00; W1 00, counter 2; W2 (W-N 0) 90, USE runs,
      *> counter 0; W3 plain 90, USE runs, counter 0; W4 (W-N 5) 00,
      *> counter 1; W5 00, counter 2; W6 (W-F 9, over the page body
      *> 5: GR3 "not greater than integer-1") 90, counter 0; W7
      *> (W-F 3 again) 00, counter 1; C1 00.
      *> From 2002 the continuation is the text: see
      *> 13.18.34-LINAGE/pb7007_linage_violation_latch_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7007A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7007A.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS W-N LINES WITH FOOTING AT W-F.
       01  F1R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  W-N PIC 99 VALUE 5.
       01  W-F PIC 99 VALUE 3.
       01  LC PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1P.
           DISPLAY "USE " ST.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT F1.
           DISPLAY "O1 " ST.
           MOVE "L1  " TO F1R.
           WRITE F1R.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W1 " ST " " LC.
           MOVE 0 TO W-N.
           MOVE "L2  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W2 " ST " " LC.
           MOVE "L3  " TO F1R.
           WRITE F1R.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W3 " ST " " LC.
           MOVE 5 TO W-N.
           MOVE "L4  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W4 " ST " " LC.
           MOVE "L5  " TO F1R.
           WRITE F1R.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W5 " ST " " LC.
           MOVE 9 TO W-F.
           MOVE "L6  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W6 " ST " " LC.
           MOVE 3 TO W-F.
           MOVE "L7  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W7 " ST " " LC.
           CLOSE F1.
           DISPLAY "C1 " ST.
           STOP RUN.
