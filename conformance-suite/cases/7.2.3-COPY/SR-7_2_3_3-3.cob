      *>--- conformance-case
      *> id: SR-7_2_3_3-3
      *> rules: [SR-7.2.3.3-3]
      *> accept: {from: 2023}
      *> files: [CPYONE.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.3 SR3 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.2.3.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYUNQ.
       PROCEDURE DIVISION.
           COPY CPYONE.
           COPY CPYONE.
           STOP RUN.
