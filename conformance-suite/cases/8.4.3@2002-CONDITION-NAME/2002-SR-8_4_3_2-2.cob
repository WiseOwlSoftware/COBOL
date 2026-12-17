      *>--- conformance-case
      *> id: 2002-SR-8_4_3_2-2
      *> rules: [2002-SR-8.4.3.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.3.2 SR2 (Condition-name). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
           05 FLAG PIC X VALUE "Y".
               88 IS-ON VALUE "Y".
       01 REC-B.
           05 FLAG PIC X VALUE "N".
               88 IS-ON VALUE "Y".
       PROCEDURE DIVISION.
           IF IS-ON OF FLAG OF REC-A
               DISPLAY "A ON"
           ELSE
               DISPLAY "A OFF"
           END-IF
           IF IS-ON IN REC-B
               DISPLAY "B ON"
           ELSE
               DISPLAY "B OFF"
           END-IF
           STOP RUN.
