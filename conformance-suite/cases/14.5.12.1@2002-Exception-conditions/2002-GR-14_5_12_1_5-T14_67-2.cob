      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_67-2
      *> rules: [2002-GR-14.5.12.1.5-T14.67, 2014-GR-14.6.12.1.5-T14.78]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 67 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> NOT PORTABLE: "The runtime resources that are checked in order
      *> to determine the availability of the called program for
      *> execution are defined by the implementor" (§2002:14.8.4.3
      *> GR3c, §2014:14.9.4.3 GR3c), and no text says when a recursion
      *> meets their end: an implementation that keeps its activations
      *> in the heap goes on until the computer has no more storage.
       >>TURN EC-PROGRAM-RESOURCES CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECUR RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9(9) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RES-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       RES-PARA.
           DISPLAY "RESOURCES".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           IF DEPTH = 0 DISPLAY "START".
           ADD 1 TO DEPTH.
           CALL "RECUR".
           DISPLAY "NOT REACHED".
           STOP RUN.
       END PROGRAM RECUR.
