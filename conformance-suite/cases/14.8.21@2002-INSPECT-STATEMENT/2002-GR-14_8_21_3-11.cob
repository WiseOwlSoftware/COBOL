      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-11
      *> rules: [2002-GR-14.8.21.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR11 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TALLY1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR   PIC X(10) VALUE "AABAACAAAD".
       01 WS-STR2  PIC X(4)  VALUE "BAAA".
       01 CNT-ALL  PIC 9(2)  VALUE ZERO.
       01 CNT-LEAD PIC 9(2)  VALUE ZERO.
       01 CNT-CHR  PIC 9(2)  VALUE ZERO.
       01 CNT-NONE PIC 9(2)  VALUE ZERO.
       01  CNT-ALL-E PIC Z9.
       01  CNT-LEAD-E PIC Z9.
       01  CNT-CHR-E PIC Z9.
       01  CNT-NONE-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-STR TALLYING CNT-ALL FOR ALL "AA".
           INSPECT WS-STR TALLYING CNT-LEAD FOR LEADING "A".
           INSPECT WS-STR TALLYING CNT-CHR FOR CHARACTERS.
           INSPECT WS-STR2 TALLYING CNT-NONE FOR LEADING "A".
           MOVE CNT-ALL TO CNT-ALL-E
           DISPLAY CNT-ALL-E.
           MOVE CNT-LEAD TO CNT-LEAD-E
           DISPLAY CNT-LEAD-E.
           MOVE CNT-CHR TO CNT-CHR-E
           DISPLAY CNT-CHR-E.
           MOVE CNT-NONE TO CNT-NONE-E
           DISPLAY CNT-NONE-E.
           STOP RUN.
