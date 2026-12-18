      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_3-3
      *> rules: [2002-GR-14.5.12.1.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.3 GR3 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "ABCDEF" DELIMITED BY SIZE INTO WS-X
               ON OVERFLOW
                   DISPLAY "OVERFLOW"
               NOT ON OVERFLOW
                   DISPLAY "NO OVERFLOW"
           END-STRING
           DISPLAY WS-X
           DISPLAY "DONE"
           STOP RUN.
