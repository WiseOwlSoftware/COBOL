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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> permitted form (SAME AS under a group with no GROUP-USAGE, SIGN
      *> or USAGE clause) is right, but it DISPLAYs unedited numeric
      *> LEN-OUT and groups holding numeric T-B; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TEMPLATE-REC.
          05 T-A PIC X(3).
          05 T-B PIC X(2).
       01 OUTER-GRP.
          05 COPY-REC SAME AS TEMPLATE-REC.
          05 LAST-FLD PIC X(1).
       01 LEN-OUT PIC Z9.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO T-A OF COPY-REC OF OUTER-GRP.
           MOVE "07" TO T-B OF COPY-REC OF OUTER-GRP.
           MOVE "Q" TO LAST-FLD.
           DISPLAY COPY-REC.
           DISPLAY OUTER-GRP.
           MOVE FUNCTION LENGTH(COPY-REC) TO LEN-OUT.
           DISPLAY LEN-OUT.
           MOVE FUNCTION LENGTH(OUTER-GRP) TO LEN-OUT.
           DISPLAY LEN-OUT.
           STOP RUN.
