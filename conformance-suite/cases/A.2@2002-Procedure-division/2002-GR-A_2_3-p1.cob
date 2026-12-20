      *>--- conformance-case
      *> id: 2002-GR-A_2_3-p1
      *> rules: [2002-GR-A.2.3-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3 p1 (Procedure division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> A.2.3.1: the 2002 ENABLE statement has no KEY phrase (the 1985
      *> password phrase was removed), so ENABLE OUTPUT OUT-CD WITH KEY
      *> "SECRET" is not 2002 COBOL; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENABTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT.
       01 OUT-AREA.
          02 OUT-DEST-COUNT PIC 9(4).
          02 OUT-TEXT-LEN   PIC 9(4).
          02 OUT-STATUS     PIC XX.
          02 OUT-ERR        PIC X.
          02 OUT-DEST       PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-DEST-COUNT
           MOVE "TERM01" TO OUT-DEST
           ENABLE OUTPUT OUT-CD
           DISPLAY "AFTER ENABLE"
           STOP RUN.
