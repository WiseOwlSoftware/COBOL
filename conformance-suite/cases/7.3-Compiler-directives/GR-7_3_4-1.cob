      *>--- conformance-case
      *> id: GR-7_3_4-1
      *> rules: [GR-7.3.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.4 GR1 (Compiler directives). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRREP.
       PROCEDURE DIVISION.
       >>DEFINE VAL-A AS 1
       REPLACE ==VAL-A== BY ==VAL-B==.
       >>IF VAL-A IS DEFINED
           DISPLAY "DIRECTIVE NOT REPLACED"
       >>ELSE
           DISPLAY "DIRECTIVE REPLACED"
       >>END-IF
           STOP RUN.
