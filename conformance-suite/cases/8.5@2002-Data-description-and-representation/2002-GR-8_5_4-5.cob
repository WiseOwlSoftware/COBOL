      *>--- conformance-case
      *> id: 2002-GR-8_5_4-5
      *> rules: [2002-GR-8.5.4-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.4 GR5 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SP      PIC X(5) VALUE SPACES.
       01 WS-LEN     PIC 9.
       01 WS-OUT     PIC X(7) VALUE ALL "*".
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-SP)) TO WS-LEN
           DISPLAY WS-LEN
           DISPLAY "[" FUNCTION TRIM(WS-SP) "]"
           MOVE SPACES TO WS-OUT
           STRING "A" FUNCTION TRIM(WS-SP) "B"
               DELIMITED BY SIZE INTO WS-OUT
           END-STRING
           DISPLAY "[" WS-OUT "]"
           STOP RUN.
