      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-4
      *> rules: [2002-SR-13.16.47.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR4 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-NUM TYPEDEF PIC 9(2).
       01  SRC-REC.
           05  SRC-A PIC X(3).
           05  SRC-B TYPE T-NUM.
       01  DST-REC.
           05  DST-COPY SAME AS SRC-REC.
       01  LEN-OUT PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO SRC-A OF SRC-REC
           MOVE 42 TO SRC-B OF SRC-REC
           MOVE SRC-REC TO DST-COPY
           DISPLAY SRC-A OF DST-COPY
           DISPLAY SRC-B OF DST-COPY
           MOVE FUNCTION LENGTH(DST-COPY) TO LEN-OUT
           DISPLAY LEN-OUT
           STOP RUN.
