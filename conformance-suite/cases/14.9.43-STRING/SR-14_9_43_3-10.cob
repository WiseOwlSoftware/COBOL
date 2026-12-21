      *>--- conformance-case
      *> id: SR-14_9_43_3-10
      *> rules: [SR-14.9.43.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.43.3 SR10 (STRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(5) VALUE "HELLO".
       01 DST PIC X(12) VALUE ALL "*".
       PROCEDURE DIVISION.
           STRING SRC DELIMITED BY SIZE
                  "-AB" DELIMITED BY SIZE
             INTO DST
           END-STRING
           DISPLAY "[" DST "]"
           DISPLAY "[" SRC "]"
           STOP RUN.
