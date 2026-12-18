      *>--- conformance-case
      *> id: 2002-SR-14_8_21_2-6
      *> rules: [2002-SR-14.8.21.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR6 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(8) VALUE "ABXABYAB".
       01  WS-B        PIC X(5) VALUE "QXYZQ".
       01  WS-C        PIC X(6) VALUE "ABABQQ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-A REPLACING ALL "AB" BY ZEROS.
           DISPLAY WS-A.
           INSPECT WS-B REPLACING ALL "XYZ" BY SPACE.
           DISPLAY "[" WS-B "]".
           INSPECT WS-C REPLACING ALL "AB" BY "CD".
           DISPLAY WS-C.
           STOP RUN.
