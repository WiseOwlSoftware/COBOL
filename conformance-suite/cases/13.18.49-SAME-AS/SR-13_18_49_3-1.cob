      *>--- conformance-case
      *> id: SR-13_18_49_3-1
      *> rules: [SR-13.18.49.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.3 SR1 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.49.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SRC.
           05  SRC-T        PIC X(2) OCCURS 3 TIMES.
           05  SRC-N        PIC 9(2).
       01  WS-COPY SAME AS WS-SRC.
       01  WS-LEN           PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO SRC-T OF WS-COPY (1)
           MOVE "CD" TO SRC-T OF WS-COPY (2)
           MOVE "EF" TO SRC-T OF WS-COPY (3)
           MOVE 9 TO SRC-N OF WS-COPY
           DISPLAY WS-COPY
           DISPLAY SRC-T OF WS-COPY (2)
           MOVE FUNCTION LENGTH(WS-COPY) TO WS-LEN
           DISPLAY WS-LEN
           STOP RUN.
