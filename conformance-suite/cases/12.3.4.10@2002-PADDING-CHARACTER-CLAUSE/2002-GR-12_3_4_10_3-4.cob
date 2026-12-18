      *>--- conformance-case
      *> id: 2002-GR-12_3_4_10_3-4
      *> rules: [2002-GR-12.3.4.10.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.10.3 GR4 (PADDING CHARACTER clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Does the 2002 text give the padding
      *> character, or its CODE-SET conversion at OPEN, any effect a
      *> conforming program can observe, given that padding is never
      *> part of a record a READ returns? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH-1 IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAD-FILE ASSIGN TO "PADFILE"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "*"
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PAD-FILE
           CODE-SET IS ALPH-1.
       01  PAD-REC                PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT                PIC XX.
       01  WS-EOF                 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PAD-FILE
           MOVE "REC1 ALPHA" TO PAD-REC
           WRITE PAD-REC
           MOVE "REC2 BETA" TO PAD-REC
           WRITE PAD-REC
           CLOSE PAD-FILE
           OPEN INPUT PAD-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ PAD-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY PAD-REC
               END-READ
           END-PERFORM
           CLOSE PAD-FILE
           DISPLAY "EOF"
           STOP RUN.
