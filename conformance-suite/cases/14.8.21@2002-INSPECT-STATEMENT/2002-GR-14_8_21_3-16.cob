      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-16
      *> rules: [2002-GR-14.8.21.3-16, 2014-GR-14.9.21.3-8,
      *>    2014-GR-14.9.21.3-17]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.21.3 GR16 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPR16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10) VALUE "AABAACAADA".
       01 WS-B PIC X(10) VALUE "AABAACAADA".
       01 WS-C PIC X(10) VALUE "AABAACAADA".
       01 WS-D PIC X(10) VALUE "AABAACAADA".
       01 WS-E PIC X(10) VALUE "AABAACAADA".
       01 WS-F PIC X(3) VALUE "BAA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-A REPLACING LEADING "A" BY "X"
           INSPECT WS-B REPLACING FIRST "A" BY "Y"
           INSPECT WS-C REPLACING ALL "A" BY "Z"
           INSPECT WS-D REPLACING CHARACTERS BY "*" AFTER "C"
           INSPECT WS-E REPLACING FIRST "A" BY "1"
                                  FIRST "A" BY "2"
           INSPECT WS-F REPLACING LEADING "A" BY "X"
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY WS-C
           DISPLAY WS-D
           DISPLAY WS-E
           DISPLAY WS-F
           STOP RUN.
