      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-6
      *> rules: [2002-GR-14.8.46.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.3 GR6 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALDST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-NUM PIC 9(5) VALUE 0.
       01 OUT-TXT PIC X(4) VALUE "ZZZZ".
       01 IN-REC.
          05 IN-NUM PIC 9(3) VALUE 42 DESTINATION IS OUT-NUM.
          05 IN-TXT PIC X(2) VALUE "AB" DESTINATION IS OUT-TXT.
       PROCEDURE DIVISION.
           DISPLAY "[" OUT-NUM "]"
           DISPLAY "[" OUT-TXT "]"
           VALIDATE IN-REC
           DISPLAY "[" OUT-NUM "]"
           DISPLAY "[" OUT-TXT "]"
           STOP RUN.
