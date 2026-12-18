      *>--- conformance-case
      *> id: 2002-SR-7_1_2_2-3
      *> rules: [2002-SR-7.1.2.2-3]
      *> accept: [2002]
      *> files: [COPYTEXTLONGNAMEA.cpy, COPYTEXTLONGNAMEB.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR3 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COPYUNQ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY COPYTEXTLONGNAMEA.
       COPY COPYTEXTLONGNAMEB.
       PROCEDURE DIVISION.
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
