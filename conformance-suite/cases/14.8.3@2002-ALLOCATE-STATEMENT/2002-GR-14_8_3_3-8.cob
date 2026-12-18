      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-8
      *> rules: [2002-GR-14.8.3.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.3.3 GR8 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What observable outcome, if any, does the 2002
      *> standard require for reading storage obtained by ALLOCATE
      *> arithmetic-expression-1 without INITIALIZED, given that its
      *> content is undefined? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOC8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 N PIC 9(2) VALUE 5.
       01 BUF PIC X(10) BASED.
       PROCEDURE DIVISION.
           ALLOCATE N * 2 CHARACTERS RETURNING PTR
           IF PTR = NULL
               DISPLAY "NO STORAGE"
               STOP RUN
           END-IF
           SET ADDRESS OF BUF TO PTR
           MOVE "ABCDEFGHIJ" TO BUF
           DISPLAY BUF
           FREE PTR
           DISPLAY "DONE"
           STOP RUN.
