      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_49
      *> rules: [2002-GR-14.5.12.1.5-T14.49, 2014-GR-14.9.22.3-5,
      *>    2014-GR-14.6.12.1.5-T14.60, 2002-GR-14.8.22.3-5]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 49 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NULL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-NULL.
       NULL-PARA.
           DISPLAY "EC-OO-NULL RAISED".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           SET OBJ TO NULL
           DISPLAY "BEFORE"
           INVOKE OBJ "FOO"
           STOP RUN.
