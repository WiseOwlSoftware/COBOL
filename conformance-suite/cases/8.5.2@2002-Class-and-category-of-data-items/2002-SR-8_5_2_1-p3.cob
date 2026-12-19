      *>--- conformance-case
      *> id: 2002-SR-8_5_2_1-p3
      *> rules: [2002-SR-8.5.2.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.1 p3 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHOPND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(5) VALUE "HELLO".
       01 WS-B PIC A(5) VALUE "WORLD".
       01 WS-T PIC X(11) VALUE SPACES.
       01 WS-N PIC 9(2) VALUE ZERO.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           STRING WS-A DELIMITED BY SIZE
                  " " DELIMITED BY SIZE
                  WS-B DELIMITED BY SIZE
                  INTO WS-T
           END-STRING
           DISPLAY WS-T
           INSPECT WS-A TALLYING WS-N FOR ALL "L"
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
