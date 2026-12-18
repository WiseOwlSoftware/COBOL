      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-15
      *> rules: [2002-SR-A.1.2.2-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR15 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDFILL.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COMM-IO FOR I-O
           FILLER FILLER TERM-ID TEXT-LEN FILLER STAT-KEY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHIJKL" TO TERM-ID
           MOVE 42 TO TEXT-LEN
           MOVE "99" TO STAT-KEY
           DISPLAY TERM-ID
           DISPLAY TEXT-LEN
           DISPLAY STAT-KEY
           STOP RUN.
