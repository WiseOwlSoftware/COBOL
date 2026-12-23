      *>--- conformance-case
      *> id: GR-11_6_4-4
      *> rules: [GR-11.6.4-4, 2014-FMT-14.2.1]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.6.4 GR4 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.6.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "PARAM INTERFACE OK"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. HOLDER-I USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PUT-ITEM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ITEM-REF USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION USING BY VALUE ITEM-REF.
       END METHOD PUT-ITEM.
       END INTERFACE HOLDER-I.
