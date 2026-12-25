      *>--- conformance-case
      *> id: 2002-GR-13_16_39_3-4
      *> rules: [2002-GR-13.16.39.3-4, 2014-GR-13.18.41.3-4,
      *>    GR-13.18.41.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.3 GR4 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRESWH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 FLAG PIC X VALUE "N".
          05 OPT  PIC X(3) VALUE "ABC"
                  PRESENT WHEN FLAG = "Y".
       PROCEDURE DIVISION.
           DISPLAY OPT
           MOVE "XYZ" TO OPT
           DISPLAY OPT
           VALIDATE REC
           DISPLAY FLAG OPT
           STOP RUN.
