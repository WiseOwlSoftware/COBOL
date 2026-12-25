      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-8
      *> rules: [2002-GR-14.8.21.3-8, 2014-GR-14.9.21.3-9]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.21.3 GR8 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The last line: AFTER INITIAL "BA" begins "immediately to the
      *> right of the rightmost character position of the first
      *> occurrence", at position 5, and 6 characters are left (one
      *> position after the B: 7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPGR8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(10) VALUE "AABAACAAAA".
       01 CNT1 PIC 99 VALUE 0.
       01 CNT2 PIC 99 VALUE 0.
       01 CNT3 PIC 99 VALUE 0.
       01 CNT4 PIC 99 VALUE 0.
       01 CNT5 PIC 99 VALUE 0.
       01 CNT6 PIC 99 VALUE 0.
       01  CNT1-E PIC Z9.
       01  CNT2-E PIC Z9.
       01  CNT3-E PIC Z9.
       01  CNT4-E PIC Z9.
       01  CNT5-E PIC Z9.
       01  CNT6-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT WS-TEXT TALLYING CNT1 FOR ALL "A"
               BEFORE INITIAL "B".
           INSPECT WS-TEXT TALLYING CNT2 FOR ALL "A"
               AFTER INITIAL "C".
           INSPECT WS-TEXT TALLYING CNT3 FOR CHARACTERS
               AFTER INITIAL "X".
           INSPECT WS-TEXT TALLYING CNT4 FOR ALL "A"
               BEFORE INITIAL "X".
           INSPECT WS-TEXT TALLYING CNT5 FOR CHARACTERS
               BEFORE INITIAL "B".
           INSPECT WS-TEXT TALLYING CNT6 FOR CHARACTERS
               AFTER INITIAL "BA".
           MOVE CNT1 TO CNT1-E
           DISPLAY CNT1-E.
           MOVE CNT2 TO CNT2-E
           DISPLAY CNT2-E.
           MOVE CNT3 TO CNT3-E
           DISPLAY CNT3-E.
           MOVE CNT4 TO CNT4-E
           DISPLAY CNT4-E.
           MOVE CNT5 TO CNT5-E
           DISPLAY CNT5-E.
           MOVE CNT6 TO CNT6-E
           DISPLAY CNT6-E.
           STOP RUN.
