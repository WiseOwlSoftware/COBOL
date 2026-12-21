      *>--- conformance-case
      *> id: FMT-15_70_2
      *> rules: [FMT-15.70.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.70.2 (ORD function). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the API drafts (checked
      *> against the 2023 text, §2023:15.70.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "A".
       PROCEDURE DIVISION.
           IF FUNCTION ORD ( WS-C ) = FUNCTION ORD ("A")
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFF"
           END-IF
           STOP RUN.
