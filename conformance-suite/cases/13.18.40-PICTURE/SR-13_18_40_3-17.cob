      *>--- conformance-case
      *> id: SR-13_18_40_3-17
      *> rules: [SR-13.18.40.3-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR17 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.40.3 SR17) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99PP.
       01 B PIC 9(4).
       01 C PIC PP9.
       01 E PIC 9.999.
       01 F PIC ZZ9PP.
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE 1234 TO A
           MOVE A TO B
           MOVE B TO B-E
           DISPLAY B-E
           MOVE 0.008 TO C
           MOVE C TO E
           DISPLAY E
           MOVE 12300 TO F
           DISPLAY F
           STOP RUN.
