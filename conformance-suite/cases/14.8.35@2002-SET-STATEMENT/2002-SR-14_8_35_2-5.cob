      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-5
      *> rules: [2002-SR-14.8.35.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR5 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR5: Mnemonic-name-1 shall be associated with an
      *> external switch... The implementor defines which external
      *> switches may be referenced by the SET statement; what the text
      *> leaves to the implementor, which this test does not show: SR5
      *> 'The implementor defines which external switches may be
      *> referenced by the SET statement' leaves open which switches
      *> exist and are settable. SWITCH-1 is an implementor-name no
      *> conforming compiler must define (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.1-140); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SW-STATE PIC X VALUE 'N'.
           88  SW-ON  VALUE 'Y' FALSE 'N'.
           88  SW-OFF VALUE 'N'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW-ON TO TRUE
           IF SW-ON
               DISPLAY "SWITCH ON"
           ELSE
               DISPLAY "SWITCH NOT ON"
           END-IF
           SET SW-ON TO FALSE
           IF SW-OFF
               DISPLAY "SWITCH OFF"
           ELSE
               DISPLAY "SWITCH NOT OFF"
           END-IF
           STOP RUN.
