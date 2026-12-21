      *>--- conformance-case
      *> id: GR-8_4_3_11_4-1
      *> rules: [GR-8.4.3.11.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.11.4 GR1 (Data-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.11.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A            PIC X(5) VALUE "HELLO".
       01  B            PIC X(5) VALUE "WORLD".
       01  P            USAGE POINTER.
       01  L            PIC X(5) BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF A
           IF P = ADDRESS OF A
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF P = ADDRESS OF B
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           SET ADDRESS OF L TO P
           DISPLAY L
           SET ADDRESS OF L TO ADDRESS OF B
           DISPLAY L
           STOP RUN.
