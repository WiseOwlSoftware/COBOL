      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_2-p2
      *> rules: [2002-GR-8.5.1.5.2-p2, 2014-GR-8.5.1.5.1-p2,
      *>    2014-GR-8.5.1.5.2-p2, 2002-GR-8.5.1.5.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.5.2 p2 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PTR-G   USAGE POINTER.
       01  PTR-N   USAGE POINTER.
       01  OUTER.
           05  LEAD-X      PIC X.
           05  GRP.
               10  NAT-ITEM    PIC N(3) USAGE NATIONAL.
               10  ALP-ITEM    PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PTR-G TO ADDRESS OF GRP
           SET PTR-N TO ADDRESS OF NAT-ITEM
           IF PTR-G = PTR-N
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
