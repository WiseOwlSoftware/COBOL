      *>--- conformance-case
      *> id: GR-7_2_4_4-10
      *> rules: [GR-7.2.4.4-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.4.4 GR10 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL1.
       REPLACE ==LONGLIT== BY
           =="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"==.
       PROCEDURE DIVISION.
           DISPLAY "PREFIX-TEXT-1234567890" LONGLIT
           DISPLAY LONGLIT "-TAIL-PART-OF-LINE" LONGLIT
           STOP RUN.
