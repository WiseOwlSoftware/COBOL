      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-9
      *> rules: [2002-SR-13.16.47.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR9 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TEMPLATE-REC.
          05 T-A PIC X(3).
          05 T-B PIC 9(2).
       01 OUTER-GRP.
          05 COPY-REC SAME AS TEMPLATE-REC.
          05 LAST-FLD PIC X(1).
       01 LEN-OUT PIC 99.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO T-A OF COPY-REC OF OUTER-GRP.
           MOVE 7 TO T-B OF COPY-REC OF OUTER-GRP.
           MOVE "Q" TO LAST-FLD.
           DISPLAY COPY-REC.
           DISPLAY OUTER-GRP.
           MOVE FUNCTION LENGTH(COPY-REC) TO LEN-OUT.
           DISPLAY LEN-OUT.
           STOP RUN.
