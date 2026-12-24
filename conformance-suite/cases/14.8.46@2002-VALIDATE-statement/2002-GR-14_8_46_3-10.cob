      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-10
      *> rules: [2002-GR-14.8.46.3-10, 2014-GR-14.9.46.3-10]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR10 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-FLD PIC X(3) VALUE SPACES.
       01 REC.
          05 DFLT PIC X(3) VALUE "ABC".
          05 FLD  PIC X(3) VALUE "XYZ"
                DESTINATION OUT-FLD
                DEFAULT IS DFLT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           VALIDATE REC
           DISPLAY OUT-FLD
           DISPLAY REC
           STOP RUN.
