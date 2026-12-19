      *>--- conformance-case
      *> id: SR-7_2_4_3-9
      *> rules: [SR-7.2.4.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.4.3 SR9 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.4.3 SR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VALUE PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       REPLACE ==X== BY =="ONE"==
               ==
           A123456789B123456789C123456789D123456789E123456789F123456789
               == BY ==WS-VALUE==.
           DISPLAY X
           DISPLAY
           A123456789B123456789C123456789D123456789E123456789F123456789
           STOP RUN.
       REPLACE OFF.
