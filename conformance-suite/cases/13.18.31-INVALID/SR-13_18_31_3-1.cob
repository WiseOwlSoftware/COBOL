      *>--- conformance-case
      *> id: SR-13_18_31_3-1
      *> rules: [SR-13.18.31.3-1, SR-8.10-T3.8, 2014-FMT-13.16.1,
      *>    2014-SR-13.18.31.2-1, 2014-GR-13.18.62.3-1,
      *>    DOC-A.4.14-4, GR-13.18.62.4-1, 2014-SR-8.10-T1.56,
      *>    2014-DOC-A.4.13-4]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.31.3 SR1 (INVALID clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: the clause is INVALID WHEN condition-1
      *> (§2023:13.18.31.2), and it sets the indicator invalid on
      *> relation (§2023:13.18.31.4 GR3), so the status is reported ON
      *> RELATION; the VALIDATE-STATUS entry lies outside the validated
      *> record (§2023:14.9.50.3 SR3).
      *> Fails if INVALID is refused for a numeric item, or its
      *> condition does not set the indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 ITEM PIC 9 INVALID WHEN ITEM = 5.
       01 FLAG PIC X
             VALIDATE-STATUS IS "B" WHEN ERROR ON RELATION FOR ITEM
             VALIDATE-STATUS IS "G" WHEN NO ERROR ON RELATION
             FOR ITEM.
       PROCEDURE DIVISION.
           MOVE 5 TO ITEM
           VALIDATE REC
           DISPLAY FLAG
           MOVE 3 TO ITEM
           VALIDATE REC
           DISPLAY FLAG
           STOP RUN.
