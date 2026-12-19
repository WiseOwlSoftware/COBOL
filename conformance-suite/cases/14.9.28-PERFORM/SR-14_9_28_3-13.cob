      *>--- conformance-case
      *> id: SR-14_9_28_3-13
      *> rules: [SR-14.9.28.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.3 SR13 (PERFORM statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P-ONE THRU P-THREE
           MOVE WS-N TO WS-N-E
           DISPLAY "COUNT " WS-N-E
           STOP RUN.
       P-ONE.
           ADD 1 TO WS-N
           DISPLAY "ONE".
       P-TWO.
           ADD 1 TO WS-N
           DISPLAY "TWO".
       P-THREE.
           ADD 1 TO WS-N
           DISPLAY "THREE".
