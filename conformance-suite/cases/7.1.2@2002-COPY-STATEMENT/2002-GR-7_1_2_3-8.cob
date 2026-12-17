      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-8
      *> rules: [2002-GR-7.1.2.3-8]
      *> accept: [2002]
      *> files: [LIBTXT.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR8 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XVAL PIC X(8) VALUE "ORIGINAL".
       01 YVAL PIC X(8) VALUE "REPLACED".
       PROCEDURE DIVISION.
           COPY LIBTXT REPLACING XVAL BY YVAL.
           STOP RUN.
