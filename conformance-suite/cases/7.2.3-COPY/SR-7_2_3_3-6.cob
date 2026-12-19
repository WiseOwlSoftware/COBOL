      *>--- conformance-case
      *> id: SR-7_2_3_3-6
      *> rules: [SR-7.2.3.3-6]
      *> accept: {from: 2023}
      *> files: [CPYTXT.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.3 SR6 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.3.3 SR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY CPYTXT REPLACING ==DISPLAY, "ORIG"==
                              BY ==DISPLAY "REPL"==.
           DISPLAY "DONE".
           STOP RUN.
