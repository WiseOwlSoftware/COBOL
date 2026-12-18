      *>--- conformance-case
      *> id: 2002-SR-A_2_3_2-2
      *> rules: [2002-SR-A.2.3.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3.2 SR2 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENBLIO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD IO-CD FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO IO-LEN
           DISPLAY IO-LEN
           IF WS-FLAG = "Y"
               ENABLE I-O TERMINAL IO-CD WITH KEY "PASSWORD"
               DISPLAY "ENABLED"
           ELSE
               DISPLAY "ENABLE I-O SKIPPED"
           END-IF
           STOP RUN.
