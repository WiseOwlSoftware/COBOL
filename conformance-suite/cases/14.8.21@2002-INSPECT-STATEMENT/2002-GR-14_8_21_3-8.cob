      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-8
      *> rules: [2002-GR-14.8.21.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR8 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           DISPLAY CNT1.
           DISPLAY CNT2.
           DISPLAY CNT3.
           DISPLAY CNT4.
           DISPLAY CNT5.
           STOP RUN.
