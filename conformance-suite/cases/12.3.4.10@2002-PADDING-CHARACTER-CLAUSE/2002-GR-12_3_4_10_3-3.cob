      *>--- conformance-case
      *> id: 2002-GR-12_3_4_10_3-3
      *> rules: [2002-GR-12.3.4.10.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.10.3 GR3 (PADDING CHARACTER clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Does the 2002 text define any
      *> program-observable effect of the padding character (records
      *> read back, file content) by which '#' fixed at OPEN can be told
      *> from a later '@'? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADCHR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAD-FILE ASSIGN TO "PADFILE"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PAD-CHAR
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  PAD-FILE.
       01  PAD-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC X VALUE "*".
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "#" TO PAD-CHAR
           OPEN OUTPUT PAD-FILE
           DISPLAY FS
           MOVE "@" TO PAD-CHAR
           MOVE "ABCDEFGHIJ" TO PAD-REC
           WRITE PAD-REC
           DISPLAY FS
           CLOSE PAD-FILE
           OPEN INPUT PAD-FILE
           MOVE SPACES TO PAD-REC
           READ PAD-FILE
           DISPLAY FS
           DISPLAY PAD-REC
           DISPLAY PAD-CHAR
           CLOSE PAD-FILE
           STOP RUN.
