      *>--- conformance-case
      *> id: 2002-SR-14_8_40_2-1-legal
      *> rules: [2002-SR-14.8.40.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.2 SR1 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Format 2 composite excludes "the data item that follow the word
      *> GIVING": A and B give 18 digits, so the form is legal. But
      *> DISPLAY C shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A           PIC 9(18) VALUE 5.
       01  B           PIC 9(18) VALUE 12.
       01  C           PIC 9V9(17) VALUE 0.
       01  E           PIC 9.9(17).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT A FROM B GIVING C
           MOVE C TO E
           DISPLAY E
           STOP RUN.
