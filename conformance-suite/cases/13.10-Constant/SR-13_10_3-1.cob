      *>--- conformance-case
      *> id: SR-13_10_3-1
      *> rules: [SR-13.10.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR1 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.10.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-N     CONSTANT AS 3.
       01  C-PRICE CONSTANT AS 12.50.
       01  W-TAB.
           05  W-EL PIC 9 OCCURS C-N TIMES.
       01  W-PRICE PIC 99V99 VALUE C-PRICE.
       01  E-PRICE PIC 99.99.
       01  E-N     PIC 9.
       01  E-N-E PIC X.
       PROCEDURE DIVISION.
           MOVE W-PRICE TO E-PRICE
           DISPLAY E-PRICE
           MOVE C-N TO E-N
           MOVE E-N TO E-N-E
           DISPLAY E-N-E
           STOP RUN.
