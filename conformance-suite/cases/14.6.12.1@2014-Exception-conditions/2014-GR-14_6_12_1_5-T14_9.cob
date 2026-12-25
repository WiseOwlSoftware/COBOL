      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_9
      *> rules: [2014-GR-14.6.12.1.5-T14.9, GR-14.6.13.1.6-T13.10,
      *>    2002-GR-14.5.12.1.5-T14.8, GR-8.6.5-p2]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 9 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EC-BOUND-PTR is Fatal (Table 14): the declarative completes
      *> normally, so the run unit terminates abnormally
      *> (ISO 2014 14.6.12.1.2 rule 2).
       >>TURN EC-BOUND-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRFAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 B-ITEM PIC X(5) BASED.
       01 W PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       BND-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-PTR.
       BND-PARA.
           DISPLAY "CAUGHT " FUNCTION EXCEPTION-STATUS(1:12).
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "START"
           ALLOCATE 5 CHARACTERS RETURNING P
           SET Q TO P
           FREE P
           SET ADDRESS OF B-ITEM TO Q
           MOVE B-ITEM TO W
           DISPLAY "NOT REACHED"
           STOP RUN.
