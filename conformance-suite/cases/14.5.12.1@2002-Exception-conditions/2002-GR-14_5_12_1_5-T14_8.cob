      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_8
      *> rules: [2002-GR-14.5.12.1.5-T14.8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 8 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNDPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ITEM PIC X(5) VALUE "HELLO".
       01 W-PTR USAGE POINTER.
       01 B-ITEM PIC X(5) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BND-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-PTR.
       BND-PARA.
           DISPLAY "BOUND-PTR"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           SET W-PTR TO ADDRESS OF W-ITEM
           SET W-PTR UP BY 1000
           SET ADDRESS OF B-ITEM TO W-PTR
           DISPLAY B-ITEM
           STOP RUN.
