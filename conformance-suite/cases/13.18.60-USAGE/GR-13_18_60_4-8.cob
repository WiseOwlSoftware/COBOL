      *>--- conformance-case
      *> id: GR-13_18_60_4-8
      *> rules: [GR-13.18.60.4-8, RV-15.14.1-p2, 2014-GR-13.18.60.3-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR8 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.60.4 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(5) USAGE NATIONAL VALUE N"HELLO".
       01 N3 PIC N(1).
       01 X1 PIC X(1).
       01 R PIC 9(2).
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION BYTE-LENGTH(N1)
               / FUNCTION BYTE-LENGTH(N3)
           MOVE R TO R-E
           DISPLAY R-E
           IF FUNCTION MOD(FUNCTION BYTE-LENGTH(N3),
                  FUNCTION BYTE-LENGTH(X1)) = 0
              AND FUNCTION BYTE-LENGTH(N3) >=
                  FUNCTION BYTE-LENGTH(X1)
               DISPLAY "MULTIPLE"
           ELSE
               DISPLAY "NOT MULTIPLE"
           END-IF
           STOP RUN.
