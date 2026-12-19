      *>--- conformance-case
      *> id: SR-14_9_44_3-3
      *> rules: [SR-14.9.44.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.44.3 SR3 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.44.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 100.
       01 WS-B PIC 9(3) VALUE 0.
       01 WS-C PIC 9(3)V9 VALUE 10.0.
       01 WS-E PIC ZZ9.9.
       01  WS-A-E PIC ZZ9.
       01  WS-B-E PIC ZZ9.
       PROCEDURE DIVISION.
           SUBTRACT 25 FROM WS-A
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           SUBTRACT 3 FROM 10 GIVING WS-B
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           SUBTRACT -5 FROM WS-A
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           SUBTRACT 2.5 FROM WS-C
           MOVE WS-C TO WS-E
           DISPLAY WS-E
           STOP RUN.
