      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-18
      *> rules: [2002-GR-14.8.21.3-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR18 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR  PIC X(8) VALUE "AABAACAA".
       01 WS-C1   PIC 9(4) VALUE 0.
       01 WS-C2   PIC 9(4) VALUE 0.
       01  WS-C1-E PIC ZZZ9.
       01  WS-C2-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-STR TALLYING WS-C1 FOR ALL "A"
               REPLACING ALL "A" BY "X".
           MOVE WS-C1 TO WS-C1-E
           DISPLAY WS-C1-E.
           DISPLAY WS-STR.
           INSPECT WS-STR TALLYING WS-C2 FOR ALL "X"
               REPLACING ALL "B" BY "X".
           MOVE WS-C2 TO WS-C2-E
           DISPLAY WS-C2-E.
           DISPLAY WS-STR.
           STOP RUN.
