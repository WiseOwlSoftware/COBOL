      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-26
      *> rules: [2002-GR-A.1.2.3-26]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR26 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDMDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N                PIC 9.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CQ
           MESSAGE DATE IS MDATE
           MESSAGE TIME IS MTIME
           TEXT LENGTH IS TLEN
           END KEY IS EKEY
           STATUS KEY IS SKEY
           MESSAGE COUNT IS MCOUNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (MDATE) TO N
           DISPLAY N
           STOP RUN.
