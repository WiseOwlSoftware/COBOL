      *>--- conformance-case
      *> id: GR-6_5-8
      *> rules: [GR-6.5-8, 2014-GR-6.2.2-T1.3, 2014-GR-6.5-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.5 GR8 (Reference format). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:6.5 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCONT.
       PROCEDURE DIVISION.
           DISPLAY "ABC"-
               "DEF"-
               "GHI"
           STOP RUN.
