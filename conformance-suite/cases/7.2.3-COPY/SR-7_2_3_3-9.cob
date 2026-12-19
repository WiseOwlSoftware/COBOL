      *>--- conformance-case
      *> id: SR-7_2_3_3-9
      *> rules: [SR-7.2.3.3-9]
      *> accept: {from: 2023}
      *> files: [LONGCPY.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.3 SR9 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.3.3 SR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TCOPYTW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY LONGCPY.
       PROCEDURE DIVISION.
           DISPLAY WS-LONG
           STOP RUN.
