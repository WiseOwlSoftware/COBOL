      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-2
      *> rules: [2002-SR-13.16.47.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR2 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC.
           05  SRC-A        PIC X(3).
           05  SRC-B        PIC 9(2).
       01  DST SAME AS SRC.
       01  OTHER-ITEM       PIC X(5).
       01  LEN-OUT          PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QRS" TO SRC-A OF SRC
           MOVE 7 TO SRC-B OF SRC
           MOVE "ABC" TO SRC-A OF DST
           MOVE 42 TO SRC-B OF DST
           MOVE ALL "Z" TO OTHER-ITEM
           DISPLAY DST
           DISPLAY SRC
           MOVE FUNCTION LENGTH(DST) TO LEN-OUT
           DISPLAY LEN-OUT
           DISPLAY OTHER-ITEM
           STOP RUN.
