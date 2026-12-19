      *>--- conformance-case
      *> id: SR-13_18_31_3-1
      *> rules: [SR-13.18.31.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.31.3 SR1 (INVALID clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 ITEM PIC 9 INVALID WHEN 5.
          05 FLAG PIC X
             VALIDATE-STATUS IS "B" WHEN ERROR ON CONTENT FOR ITEM
             VALIDATE-STATUS IS "G" WHEN NO ERROR ON CONTENT
             FOR ITEM.
       PROCEDURE DIVISION.
           MOVE 5 TO ITEM
           VALIDATE REC
           DISPLAY FLAG
           MOVE 3 TO ITEM
           VALIDATE REC
           DISPLAY FLAG
           STOP RUN.
