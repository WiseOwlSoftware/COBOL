      *>--- conformance-case
      *> id: SR-13_18_62_3-2
      *> rules: [SR-13.18.62.3-2, 2014-SR-13.18.62.2-2,
      *>    2014-GR-13.18.62.3-3]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR2 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.62.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 IN-NUM   PIC 9(3).
       01 FLAGS.
          05 ERR-FLAG PIC X
             VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
             FOR IN-NUM.
          05 OK-FLAG  PIC X
             VALIDATE-STATUS IS "Y" WHEN NO ERROR ON FORMAT
             FOR IN-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO FLAGS
           MOVE "1A3" TO REC
           VALIDATE REC
           DISPLAY "[" ERR-FLAG "]"
           MOVE SPACES TO FLAGS
           MOVE "123" TO REC
           VALIDATE REC
           DISPLAY "[" OK-FLAG "]"
           STOP RUN.
