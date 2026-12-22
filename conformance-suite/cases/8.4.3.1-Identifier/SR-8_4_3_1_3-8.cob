      *>--- conformance-case
      *> id: SR-8_4_3_1_3-8
      *> rules: [SR-8.4.3.1.3-8, 2014-SR-8.4.2.1.2-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.1.3 SR8 (Identifier). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.1.3 SR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 5 PROPERTY.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Counter.
       01 WS PIC 9(3).
       01  WS-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "New" RETURNING OBJ
           MOVE CNT OF OBJ TO WS
           MOVE WS TO WS-E
           DISPLAY WS-E
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO WS
           MOVE WS TO WS-E
           DISPLAY WS-E
           STOP RUN.
       END PROGRAM MAINPROG.
