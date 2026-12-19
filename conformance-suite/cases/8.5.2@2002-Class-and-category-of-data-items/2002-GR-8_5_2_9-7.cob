      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-7
      *> rules: [2002-GR-8.5.2.9-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.9 GR7 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-STR   PIC X(5) VALUE "ABCDE".
       01  WS-A     PIC 9(3).
       01  WS-B     PIC 99.
       01  WS-E     PIC ZZ9.
       01  WS-A-E PIC ZZ9.
       01  WS-B-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-A = FUNCTION LENGTH (WS-STR)
                        + FUNCTION INTEGER (3.7)
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           MOVE FUNCTION MOD (17 5) TO WS-B
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           MOVE FUNCTION INTEGER-PART (42.9) TO WS-E
           DISPLAY WS-E
           STOP RUN.
