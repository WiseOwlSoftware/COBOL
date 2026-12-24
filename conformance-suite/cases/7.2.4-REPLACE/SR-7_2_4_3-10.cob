      *>--- conformance-case
      *> id: SR-7_2_4_3-10
      *> rules: [SR-7.2.4.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR10 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.4.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if the statement next to the directive lines, or one
      *> that is written over several lines, is refused or replaces
      *> nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> A directive line stands directly before the statement and one
      *> directly after it, the two legal places nearest to its operands.
       >>IF 1 = 1
       REPLACE ==VAL-LIT==
           BY
           =="REPLACED"==
           LEADING ==AB-== BY ==CD-==.
       >>END-IF
       01 AB-ITEM PIC X(8) VALUE VAL-LIT.
       01 AB-NUM PIC 9(2) VALUE 42.
       01 W-NUM-X PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY CD-ITEM
           MOVE CD-NUM TO W-NUM-X
           DISPLAY W-NUM-X
           STOP RUN.
