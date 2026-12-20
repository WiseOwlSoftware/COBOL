      *>--- conformance-case
      *> id: SR-7_2_4_3-10
      *> rules: [SR-7.2.4.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.4.3 SR10 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.4.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE ==VAL-LIT==
           BY
           =="REPLACED"==
           LEADING ==AB-== BY ==CD-==.
       01 AB-ITEM PIC X(8) VALUE VAL-LIT.
       01 AB-NUM PIC 9(2) VALUE 42.
       PROCEDURE DIVISION.
           DISPLAY CD-ITEM
           DISPLAY CD-NUM
           STOP RUN.
