      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-6
      *> rules: [2002-GR-A.1.2.3-6]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR6 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINIT.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INITIAL INPUT
           SYMBOLIC QUEUE IS CD-Q
           SYMBOLIC SUB-QUEUE-1 IS CD-S1
           SYMBOLIC SUB-QUEUE-2 IS CD-S2
           SYMBOLIC SUB-QUEUE-3 IS CD-S3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF CD-Q = SPACES
               DISPLAY "QUEUE SPACES"
           ELSE
               DISPLAY "QUEUE NOT SPACES"
           END-IF
           IF CD-S1 = SPACES
               DISPLAY "SUB-QUEUE-1 SPACES"
           ELSE
               DISPLAY "SUB-QUEUE-1 NOT SPACES"
           END-IF
           IF CD-S2 = SPACES
               DISPLAY "SUB-QUEUE-2 SPACES"
           ELSE
               DISPLAY "SUB-QUEUE-2 NOT SPACES"
           END-IF
           IF CD-S3 = SPACES
               DISPLAY "SUB-QUEUE-3 SPACES"
           ELSE
               DISPLAY "SUB-QUEUE-3 NOT SPACES"
           END-IF
           STOP RUN.
