      *>--- conformance-case
      *> id: 2002-GR-11_8_4_2-3
      *> rules: [2002-GR-11.8.4.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.4.2 GR3 (ARITHMETIC clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR3: absent ARITHMETIC clause, as if NATIVE; GR1:
      *> NATIVE techniques for expressions are those specified by the
      *> implementor and for statements those of 8.8.1.2; what the text
      *> leaves to the implementor, which this test does not show: GR1
      *> says the NATIVE techniques 'shall be those specified by the
      *> implementor'. So the default arithmetic GR3 selects has no
      *> portable effect beyond exact small-integer results. The test
      *> also DISPLAYs unedited numeric items; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITHDEF.
      * NO OPTIONS PARAGRAPH, NO ARITHMETIC CLAUSE: NATIVE APPLIES
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 7.
       01 B PIC 99 VALUE 6.
       01 R PIC 999 VALUE 0.
       01 Q PIC 99 VALUE 0.
       01 E PIC -(5)9.
       PROCEDURE DIVISION.
           COMPUTE R = A * B + 3
           MOVE R TO E
           DISPLAY E
           DIVIDE 2 INTO B GIVING Q
           MOVE Q TO E
           DISPLAY E
           ADD A TO B
           MOVE B TO E
           DISPLAY E
           STOP RUN.
