      *>--- conformance-case
      *> id: GR-8_8_4_2_1-3
      *> rules: [GR-8.8.4.2.1-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.1 GR3 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:8.8.4.2.1
      *> GR3) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM-A  PIC X(3) VALUE "ABC".
       01  ITEM-B  PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF ITEM-A = ITEM-B
               DISPLAY "ALNUM COMPARE OK"
           ELSE
               DISPLAY "ALNUM COMPARE BAD"
           END-IF
           STOP RUN.
