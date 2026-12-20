      *>--- conformance-case
      *> id: SR-13_18_29_3-1
      *> rules: [SR-13.18.29.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.29.3 SR1 (GROUP-USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUSAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE NATIONAL.
          05 A PIC N(3) VALUE N"ABC".
          05 B PIC N(2) VALUE N"DE".
       01 LEN PIC 9(2).
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(G) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           MOVE ALL N"Z" TO G
           IF A = N"ZZZ" AND B = N"ZZ"
              DISPLAY "FILLED"
           ELSE
              DISPLAY "NOT FILLED"
           END-IF
           STOP RUN.
