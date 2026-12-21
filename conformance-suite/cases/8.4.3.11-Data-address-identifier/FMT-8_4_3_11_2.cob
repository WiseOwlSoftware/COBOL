      *>--- conformance-case
      *> id: FMT-8_4_3_11_2
      *> rules: [FMT-8.4.3.11.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.11.2 (Data-address-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.11.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDROF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATA PIC X(5) VALUE "HELLO".
       01 WS-PTR USAGE POINTER.
       01 B-DATA PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF WS-DATA
           SET ADDRESS OF B-DATA TO WS-PTR
           DISPLAY B-DATA
           MOVE "WORLD" TO B-DATA
           DISPLAY WS-DATA
           IF WS-PTR = ADDRESS OF WS-DATA
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFF"
           END-IF
           STOP RUN.
