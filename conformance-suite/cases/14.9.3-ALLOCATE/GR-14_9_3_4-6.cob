      *>--- conformance-case
      *> id: GR-14_9_3_4-6
      *> rules: [GR-14.9.3.4-6, 2014-GR-14.9.3.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.4 GR6 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCINI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PTR     USAGE POINTER.
       01 WS-SIZE    PIC 9(4) VALUE 2.
       01 WS-COUNT   PIC 9(4) VALUE 0.
       01 WS-AREA    PIC X(4) BASED.
       01  WS-COUNT-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE WS-SIZE * 2 CHARACTERS INITIALIZED
               RETURNING WS-PTR
           SET ADDRESS OF WS-AREA TO WS-PTR
           IF WS-AREA = X"00000000"
               DISPLAY "ALL BINARY ZEROS"
           ELSE
               DISPLAY "NOT ZEROS"
           END-IF
           INSPECT WS-AREA TALLYING WS-COUNT FOR ALL X"00"
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E
           FREE WS-PTR
           STOP RUN.
