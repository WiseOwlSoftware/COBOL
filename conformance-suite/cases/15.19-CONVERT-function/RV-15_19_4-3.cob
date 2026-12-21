      *>--- conformance-case
      *> id: RV-15_19_4-3
      *> rules: [RV-15.19.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.19.4 RV3 (CONVERT function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.19.4 RV3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONVNAT.
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH
                (FUNCTION CONVERT ("ABC" ALPHANUMERIC NAT))
              = FUNCTION BYTE-LENGTH (N"ABC")
               DISPLAY "NATIONAL-SIZE"
           ELSE
               DISPLAY "OTHER-SIZE"
           END-IF
           IF FUNCTION CONVERT ("ABC" ALPHANUMERIC NAT) = N"ABC"
               DISPLAY "NAT-EQUAL"
           ELSE
               DISPLAY "NAT-DIFFERENT"
           END-IF
           STOP RUN.
