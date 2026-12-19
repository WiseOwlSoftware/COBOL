      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3-p2
      *> rules: [2002-SR-8.3.1.1.3-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.3 p2 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Reserved words shall not begin with digits or 'X','Y','Z'. So
      *> Z-SUM, X-ONE, 1ST-VAL and Y are valid user words. But DISPLAY
      *> Z-SUM shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVWIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z-SUM       PIC 9(3) VALUE 0.
       01  X-ONE       PIC 9(3) VALUE 4.
       01  1ST-VAL     PIC 9(3) VALUE 6.
       01  Y           PIC X(2) VALUE "OK".
       01  Z-ED        PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD X-ONE 1ST-VAL GIVING Z-SUM
           MOVE Z-SUM TO Z-ED
           DISPLAY Z-ED
           DISPLAY Y
           STOP RUN.
