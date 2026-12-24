      *>--- conformance-case
      *> id: 2002-FMT-13_9_1
      *> rules: [2002-FMT-13.9.1,
      *>    2014-FMT-13.10.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.1 (Constant entry). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w2 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLV1.
       >>DEFINE CV1 AS "XYZ"
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6).
       1 K1 CONSTANT AS 5.
       1 K2 CONSTANT IS GLOBAL 2 * 3 + 1.
       1 K3 CONSTANT BYTE-LENGTH W.
       1 K4 CONSTANT FROM CV1.
       PROCEDURE DIVISION.
           DISPLAY K1
           DISPLAY K2
           DISPLAY K3
           DISPLAY K4
           STOP RUN.
