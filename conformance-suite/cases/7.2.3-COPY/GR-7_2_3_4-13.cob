      *>--- conformance-case
      *> id: GR-7_2_3_4-13
      *> rules: [GR-7.2.3.4-13]
      *> accept: {from: 2023}
      *> files: [CPYT13.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.4 GR13 (COPY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.3.4 GR13) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYREP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY CPYT13 REPLACING ==ALPHA== BY =="*> COPY X"==.
           STOP RUN.
