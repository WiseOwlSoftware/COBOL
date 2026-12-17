      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-10
      *> rules: [2002-GR-7.1.2.3-10]
      *> accept: [2002]
      *> files: [LIBA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR10 (COPY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "XXX".
       01 Y PIC X(3) VALUE "YYY".
       01 Z PIC X(3) VALUE "ZZZ".
       PROCEDURE DIVISION.
           COPY LIBA REPLACING ==DISPLAY x== BY ==DISPLAY Y==
                               ==x== BY ==Z==.
           STOP RUN.
