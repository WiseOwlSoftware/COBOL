      *>--- conformance-case
      *> id: SR-6_2_3_2-4
      *> rules: [SR-6.2.3.2-4, SR-6.3.5-p4, GR-6.2.3.1-T1.3,
      *>    2014-GR-6.2.2-T1.3, 2014-SR-6.2.2.1-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.2.3.2 SR4 (Floating indicators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(12) VALUE "HELLO"-
              "WORLD".
       PROCEDURE DIVISION.
           DISPLAY "ABC"-
               "DEF"
           DISPLAY WS-TEXT
           STOP RUN.
