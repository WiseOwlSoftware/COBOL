      *>--- conformance-case
      *> id: SR-8_4_3_11_3-3
      *> rules: [SR-8.4.3.11.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.11.3 SR3 (Data-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.4.3.11.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDRW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-REC CONSTANT RECORD.
          05 C-A PIC X(5) VALUE "CONST".
       01 WS-REC.
          05 WS-A PIC X(5) VALUE "HELLO".
       01 WS-PTR USAGE POINTER.
       01 B-ITEM PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF WS-A
           SET ADDRESS OF B-ITEM TO WS-PTR
           DISPLAY B-ITEM
           DISPLAY C-A
           STOP RUN.
