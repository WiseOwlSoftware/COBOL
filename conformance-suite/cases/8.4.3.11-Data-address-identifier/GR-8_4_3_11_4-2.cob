      *>--- conformance-case
      *> id: GR-8_4_3_11_4-2
      *> rules: [GR-8.4.3.11.4-2, GR-8.5.2.6-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.11.4 GR2 (Data-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.11.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DADDRTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-REC TYPEDEF STRONG.
           05  T-A PIC X(3).
           05  T-N PIC 9(2).
       01  P-T TYPEDEF USAGE POINTER TO T-REC.
       01  REC TYPE T-REC.
       01  PTR TYPE P-T.
       01  BREC TYPE T-REC BASED.
       01  T-N-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO T-A OF REC
           MOVE 42 TO T-N OF REC
           SET PTR TO ADDRESS OF REC
           SET ADDRESS OF BREC TO PTR
           DISPLAY T-A OF BREC
           MOVE T-N OF BREC TO T-N-E1
           DISPLAY T-N-E1
           IF PTR = ADDRESS OF REC
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
