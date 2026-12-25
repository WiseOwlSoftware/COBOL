      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_8
      *> rules: [2002-GR-14.5.12.1.5-T14.8, 2014-GR-13.18.5.3-4,
      *>    2014-GR-14.6.12.1.5-T14.9, 2014-GR-8.6.4-p2,
      *>    2002-GR-8.6.4-p2, 2002-GR-13.16.5.3-4]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> FREE releases the storage P addresses (§2002:14.8.14.3 GR1a), so
      *> the copy Q holds an address that is not NULL and no longer of
      *> storage the program may use: basing B-ITEM on it and referring
      *> to B-ITEM raises EC-BOUND-PTR, and the declarative runs.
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
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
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
           ALLOCATE 5 CHARACTERS RETURNING P
           SET Q TO P
           FREE P
           SET ADDRESS OF B-ITEM TO Q
           DISPLAY B-ITEM
           STOP RUN.
