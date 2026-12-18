      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-1
      *> rules: [2002-GR-14.8.1.3-1]
      *> accept: [2002]
      *> stdin: 2002-GR-14_8_1_3-1.txt
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR1 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: With no operator input supplied, what data does the
      *> implementor-defined hardware device deliver to ACCEPT, and how
      *> is it converted into a PIC X(5) item, so that IN-ITEM's
      *> displayed content is decided? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 IN-ITEM  PIC X(5) VALUE "AAAAA".
          05 SENTINEL PIC X(5) VALUE "ZZZZZ".
       01 LEN-OUT     PIC 99.
       PROCEDURE DIVISION.
           ACCEPT IN-ITEM
           DISPLAY "SENTINEL=" SENTINEL
           MOVE FUNCTION LENGTH(IN-ITEM) TO LEN-OUT
           DISPLAY "LEN=" LEN-OUT
           DISPLAY "DONE"
           STOP RUN.
