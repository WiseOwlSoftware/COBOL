      *>--- conformance-case
      *> id: SR-13_18_40_3-33
      *> rules: [SR-13.18.40.3-33]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR33 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.40.4 GR17) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ED-LOC     PIC ZZ9 LOCALE SIZE 12.
       01  LEN-OUT    PIC 99.
       01  LEN-OUT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(ED-LOC) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           STOP RUN.
