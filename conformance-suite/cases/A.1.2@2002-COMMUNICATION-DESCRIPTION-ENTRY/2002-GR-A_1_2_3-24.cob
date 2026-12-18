      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-24
      *> rules: [2002-GR-A.1.2.3-24]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR24 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDIO.
       DATA DIVISION.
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
           MOVE 123456 TO M-DATE
           MOVE 1234 TO M-TIME
           MOVE "TERMINAL-A01" TO M-TERM
           MOVE 7 TO M-LEN
           MOVE "3" TO M-END
           MOVE "00" TO M-STAT
           DISPLAY IO-REC
           MOVE -5 TO M-LEN
           DISPLAY M-LEN
           DISPLAY IO-REC(27:4)
           STOP RUN.
