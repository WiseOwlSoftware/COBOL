      *>--- conformance-case
      *> id: SR-8_4_3_1_3-7
      *> rules: [SR-8.4.3.1.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.1.3 SR7 (Identifier). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.1.3 SR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PREOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OREF TO NULL
           IF OREF = NULL
              DISPLAY "NULL OK"
           ELSE
              DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
