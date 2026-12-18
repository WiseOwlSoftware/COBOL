      *>--- conformance-case
      *> id: 2002-GR-14_8_39_3-5
      *> rules: [2002-GR-14.8.39.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.3 GR5 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRPTR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TARGET    PIC X(6) VALUE ALL "X".
       01  WS-SRC1      PIC X(2) VALUE "AB".
       01  WS-SRC2      PIC X(2) VALUE "CD".
       01  WS-SRC3      PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING WS-SRC1 WS-SRC2 DELIMITED BY SIZE
               INTO WS-TARGET
           END-STRING
           DISPLAY WS-TARGET
           STRING WS-SRC3 DELIMITED BY SIZE
               INTO WS-TARGET
           END-STRING
           DISPLAY WS-TARGET
           STOP RUN.
