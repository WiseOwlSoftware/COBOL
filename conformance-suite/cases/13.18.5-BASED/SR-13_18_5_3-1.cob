      *>--- conformance-case
      *> id: SR-13_18_5_3-1
      *> rules: [SR-13.18.5.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.5.3 SR1 (BASED clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC X(5) BASED.
       01 B-NUM  PIC 9(3) BASED.
       01  B-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           ALLOCATE B-ITEM
           MOVE "HELLO" TO B-ITEM
           DISPLAY B-ITEM
           ALLOCATE B-NUM INITIALIZED
           MOVE B-NUM TO B-NUM-E
           DISPLAY B-NUM-E
           ADD 7 TO B-NUM
           MOVE B-NUM TO B-NUM-E
           DISPLAY B-NUM-E
           STOP RUN.
