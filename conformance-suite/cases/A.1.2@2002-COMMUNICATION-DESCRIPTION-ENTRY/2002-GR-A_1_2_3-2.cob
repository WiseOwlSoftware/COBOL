      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-2
      *> rules: [2002-GR-A.1.2.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR2 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CQ
           SYMBOLIC SUB-QUEUE-1 IS CSQ1
           SYMBOLIC SUB-QUEUE-2 IS CSQ2
           SYMBOLIC SUB-QUEUE-3 IS CSQ3
           MESSAGE DATE IS CDATE
           MESSAGE TIME IS CTIME
           SYMBOLIC SOURCE IS CSRC
           TEXT LENGTH IS CLEN
           END KEY IS CEND
           STATUS KEY IS CSTAT
           MESSAGE COUNT IS CCNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHIJKLMNOP" TO CQ
           DISPLAY CQ
           MOVE "0123456789ABCDEF" TO CSQ1
           DISPLAY CSQ1
           MOVE 1234567 TO CDATE
           DISPLAY CDATE
           MOVE 123456789 TO CTIME
           DISPLAY CTIME
           MOVE "SOURCE-NAME-XYZ" TO CSRC
           DISPLAY CSRC
           MOVE 98765 TO CLEN
           DISPLAY CLEN
           MOVE -42 TO CLEN
           DISPLAY CLEN
           MOVE "XYZ" TO CEND
           DISPLAY CEND
           MOVE "987" TO CSTAT
           DISPLAY CSTAT
           MOVE 7654321 TO CCNT
           DISPLAY CCNT
           STOP RUN.
