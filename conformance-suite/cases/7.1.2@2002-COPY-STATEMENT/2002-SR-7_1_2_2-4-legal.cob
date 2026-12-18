      *>--- conformance-case
      *> id: 2002-SR-7_1_2_2-4-legal
      *> rules: [2002-SR-7.1.2.2-4]
      *> accept: [2002]
      *> files: [CPYDATA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR4 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "CPYDATA".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           STOP RUN.
