      *>--- conformance-case
      *> id: 2014-SR-8_4_2_13_2-2
      *> rules: [2014-SR-8.4.2.13.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.13.2 SR2 (Program-address-identifier). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR2L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PP TO ADDRESS OF PROGRAM N"PSR2LSUB"
           IF PP = NULL DISPLAY "NULL"
           ELSE CALL PP.
           STOP RUN.
       END PROGRAM PSR2L.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR2LSUB.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "IN SUB".
           GOBACK.
       END PROGRAM PSR2LSUB.
