      *>--- conformance-case
      *> id: SR-13_18_44_3-9
      *> rules: [SR-13.18.44.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR9 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A            PIC X(4) VALUE "ABCD".
       01  WS-B REDEFINES WS-A.
           05  WS-B1       PIC X(2).
               88  B1-IS-AB      VALUE "AB".
               88  B1-IS-WX      VALUE "WX".
           05  WS-B2       PIC X(2).
       PROCEDURE DIVISION.
           IF B1-IS-AB
               DISPLAY "B1 IS AB"
           ELSE
               DISPLAY "B1 NOT AB"
           END-IF
           SET B1-IS-WX TO TRUE
           DISPLAY WS-A
           IF B1-IS-AB
               DISPLAY "B1 IS AB"
           ELSE
               DISPLAY "B1 NOT AB"
           END-IF
           STOP RUN.
