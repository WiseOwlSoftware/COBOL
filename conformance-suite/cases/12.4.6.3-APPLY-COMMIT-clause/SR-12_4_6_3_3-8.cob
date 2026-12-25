      *>--- conformance-case
      *> id: SR-12_4_6_3_3-8
      *> rules: [SR-12.4.6.3.3-8]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.3 SR8 (APPLY COMMIT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:12.4.6.3.3 SR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> WS-U depends on WS-M, and neither is specified in the clause:
      *> the two "shall each either or neither be specified".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCOMMIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON WS-N WS-T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 3.
       01 WS-T.
          05 WS-E PIC X(2) OCCURS 1 TO 5 TIMES DEPENDING ON WS-N.
       01 WS-M PIC 9 VALUE 2.
       01 WS-U.
          05 WS-V PIC X(2) OCCURS 1 TO 5 TIMES DEPENDING ON WS-M.
       01 WS-L PIC 99.
       01  WS-L-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "AABBCC" TO WS-T
           DISPLAY WS-T
           DISPLAY WS-E (2)
           MOVE FUNCTION LENGTH (WS-T) TO WS-L
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           MOVE "PPQQ" TO WS-U
           DISPLAY WS-U
           STOP RUN.
