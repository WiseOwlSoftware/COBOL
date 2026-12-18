      *>--- conformance-case
      *> id: 2002-SR-14_8_39_2-5
      *> rules: [2002-SR-14.8.39.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.2 SR5 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RECV-GRP.
          05 RECV-A PIC X(3).
          05 RECV-B PIC X(5).
       PROCEDURE DIVISION.
           MOVE ALL "*" TO RECV-GRP
           STRING "AB" DELIMITED BY SIZE
                  "CD,EF" DELIMITED BY ","
                  INTO RECV-GRP
           END-STRING
           DISPLAY RECV-GRP
           DISPLAY RECV-A
           DISPLAY RECV-B
           STOP RUN.
