      *>--- conformance-case
      *> id: 2002-GR-A_2_3-p1
      *> rules: [2002-GR-A.2.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3 p1 (Procedure division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           ENABLE OUTPUT OUT-CD WITH KEY "SECRET"
           DISPLAY "AFTER ENABLE"
           STOP RUN.
