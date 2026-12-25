      *>--- conformance-case
      *> id: SR-7_2_3_3-8
      *> rules: [SR-7.2.3.3-8, 2014-SR-7.2.2.2-8, GR-7.2.3.4-11]
      *> accept: {from: 2014}
      *> files: [TXT.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR8 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY TXT REPLACING =="OLD"==
           BY =="ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJKLMNO
      -    "PQRST"==.
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           IF WS-MSG(51:10) = "KLMNOPQRST"
               DISPLAY "CONTINUED OK"
           ELSE
               DISPLAY "CONTINUED BAD"
           END-IF
           STOP RUN.
