      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-10
      *> rules: [2002-GR-A.1.2.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR10 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG-AREA PIC X(80).
       01 FIRST-CH PIC X.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           SYMBOLIC SOURCE IS CD-SOURCE
           STATUS KEY IS CD-STATUS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUE1" TO CD-QUEUE
           MOVE SPACES TO CD-SOURCE
           RECEIVE CD-IN MESSAGE INTO MSG-AREA
               NO DATA CONTINUE
           END-RECEIVE
           MOVE CD-SOURCE (1:1) TO FIRST-CH
           IF CD-SOURCE = SPACES
               DISPLAY "VALID"
           ELSE
               IF FIRST-CH NOT = SPACE AND
                  (FIRST-CH IS ALPHABETIC OR FIRST-CH IS NUMERIC)
                   DISPLAY "VALID"
               ELSE
                   DISPLAY "INVALID"
               END-IF
           END-IF
           STOP RUN.
