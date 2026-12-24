      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3-p1-legal
      *> rules: [2002-SR-8.3.1.1.3-p1, 2014-SR-8.3.1.1.3-p1,
      *>    SR-8.3.2.4.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.3 p1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:8.3.2.4.1 p1 is the same rule. Fails if a name that only
      *> contains a reserved word is refused, or a reserved word stops
      *> being one in its statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVWORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MOVE-ITEM     PIC 9(3) VALUE 5.
       01  ADD-ITEM      PIC 9(3) VALUE 7.
       01  DATA-TEXT     PIC X(4) VALUE "DONE".
       01  MOVE-ITEM-E PIC ZZ9.
       PROCEDURE DIVISION.
       DISPLAY-PARA.
           ADD ADD-ITEM TO MOVE-ITEM
           MOVE MOVE-ITEM TO MOVE-ITEM-E
           DISPLAY MOVE-ITEM-E
           PERFORM STOP-PARA.
       STOP-PARA.
           DISPLAY DATA-TEXT
           STOP RUN.
