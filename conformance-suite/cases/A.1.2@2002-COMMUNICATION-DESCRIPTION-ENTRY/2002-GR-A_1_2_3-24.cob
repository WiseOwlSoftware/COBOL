      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-24
      *> rules: [2002-GR-A.1.2.3-24, 1985-GR-XIV.2.2.4-24]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR24 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability: the test DISPLAYs M-LEN, an unedited
      *> numeric item, and reads MOVEd numerics back as characters
      *> through IO-REC. GR24 fixes positions 1-6, 7-14, 15-26, 27-30,
      *> 31, 32-33; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDIO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E-DATE PIC Z(5)9.
       01 E-TIME PIC Z(7)9.
       01 E-LEN PIC ZZZ9.
       COMMUNICATION SECTION.
       CD IO-CD FOR I-O
           MESSAGE DATE IS M-DATE
           MESSAGE TIME IS M-TIME
           SYMBOLIC TERMINAL IS M-TERM
           TEXT LENGTH IS M-LEN
           END KEY IS M-END
           STATUS KEY IS M-STAT.
       01 IO-REC PIC X(33).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "24013112345678TERMINAL-A010042315" TO IO-REC
           DISPLAY M-TERM
           DISPLAY M-END
           DISPLAY M-STAT
           MOVE M-DATE TO E-DATE
           DISPLAY E-DATE
           MOVE M-TIME TO E-TIME
           DISPLAY E-TIME
           MOVE M-LEN TO E-LEN
           DISPLAY E-LEN
      *> A MOVE of -7 to an integer without a sign stores 7.
           MOVE -7 TO M-DATE
           MOVE -7 TO M-TIME
           MOVE -7 TO M-LEN
           DISPLAY IO-REC (1:14)
           DISPLAY IO-REC (27:4)
           IF M-DATE = 7 AND M-TIME = 7 AND M-LEN = 7
               DISPLAY "NO SIGN"
           END-IF
           STOP RUN.
