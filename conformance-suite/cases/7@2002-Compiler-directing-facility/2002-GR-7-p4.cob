      *>--- conformance-case
      *> id: 2002-GR-7-p4
      *> rules: [2002-GR-7-p4]
      *> accept: [2002]
      *> files: [WSDATA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 p4 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDFSTAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY WSDATA REPLACING ==WS-VAL== BY =="COPIED"==.
       PROCEDURE DIVISION.
           REPLACE ==XMSG== BY =="AFTER"==.
           DISPLAY WS-A
           DISPLAY XMSG
           REPLACE OFF.
           STOP RUN.
