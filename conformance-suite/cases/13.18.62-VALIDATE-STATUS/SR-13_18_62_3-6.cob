      *>--- conformance-case
      *> id: SR-13_18_62_3-6
      *> rules: [SR-13.18.62.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR6 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.50.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-AMOUNT PIC 9(5).
       01 FLAGS.
          05 OK-FLAG   PIC X
             VALIDATE-STATUS IS "Y" WHEN NO ERROR FOR IN-AMOUNT.
          05 ERR-FLAG  PIC X
             VALIDATE-STATUS IS "E" WHEN ERROR FOR IN-AMOUNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "12345" TO IN-REC
           MOVE "?" TO OK-FLAG
           MOVE "?" TO ERR-FLAG
           VALIDATE IN-REC
           DISPLAY "OK=" OK-FLAG
           MOVE "ABCDE" TO IN-REC (1:5)
           MOVE "?" TO OK-FLAG
           MOVE "?" TO ERR-FLAG
           VALIDATE IN-REC
           DISPLAY "ERR=" ERR-FLAG
           STOP RUN.
