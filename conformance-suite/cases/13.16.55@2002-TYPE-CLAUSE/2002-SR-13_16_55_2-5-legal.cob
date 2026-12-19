      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-5-legal
      *> rules: [2002-SR-13.16.55.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR5 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: SR5:
      *> No group item to which the subject of the entry is subordinate
      *> shall contain a GROUP-USAGE, SIGN, or USAGE clause. REC has
      *> none, so A and B TYPE AMOUNT-T are legal; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT-T TYPEDEF PIC 9(3).
       01 REC.
          05 A TYPE AMOUNT-T.
          05 B TYPE AMOUNT-T.
       01 XA PIC X(3) VALUE SPACES.
       01 XB PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE 123 TO A
           MOVE 7 TO B
           MOVE A TO XA
           MOVE B TO XB
           DISPLAY XA
           DISPLAY XB
           DISPLAY XA XB
           COMPUTE A = A + B
           MOVE A TO XA
           MOVE B TO XB
           DISPLAY XA XB
           STOP RUN.
