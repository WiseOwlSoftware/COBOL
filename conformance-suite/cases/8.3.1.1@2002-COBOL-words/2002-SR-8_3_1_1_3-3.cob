      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3-3
      *> rules: [2002-SR-8.3.1.1.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.3 SR3 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-VAL PIC 9(2) VALUE 12.
       01 AB-SUM PIC 9(3) VALUE 0.
       01 C-TEXT PIC X(5) VALUE "HELLO".
       01 ZZ-END PIC X(3) VALUE "END".
       01  AB-SUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       P-MAIN.
           ADD X-VAL 30 GIVING AB-SUM
           MOVE AB-SUM TO AB-SUM-E
           DISPLAY AB-SUM-E
           DISPLAY C-TEXT
           PERFORM Q-SUB
           DISPLAY ZZ-END
           STOP RUN.
       Q-SUB.
           DISPLAY "Q-SUB".
