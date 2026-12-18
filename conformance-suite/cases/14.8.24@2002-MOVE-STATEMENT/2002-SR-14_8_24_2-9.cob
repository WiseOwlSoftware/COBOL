      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-9
      *> rules: [2002-SR-14.8.24.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR9 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
           05 A PIC X(3) VALUE "AAA".
           05 B PIC X(3) VALUE "BBB".
           05 C PIC X(3) VALUE "CCC".
       01 DST1.
           05 B PIC X(3) VALUE "---".
           05 X PIC X(3) VALUE "XXX".
           05 A PIC X(3) VALUE "---".
       01 DST2.
           05 B PIC X(3) VALUE "---".
           05 X PIC X(3) VALUE "XXX".
           05 A PIC X(3) VALUE "---".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CORR SRC TO DST1
           MOVE CORRESPONDING SRC TO DST2
           DISPLAY DST1
           DISPLAY DST2
           STOP RUN.
