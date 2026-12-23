      *>--- conformance-case
      *> id: GR-14_9_48_4-1
      *> rules: [GR-14.9.48.4-1, 2014-GR-14.9.44.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.4 GR1 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC   PIC X(8) VALUE "AB;CD,EF".
       01 WS-SEMI  PIC X VALUE ";".
       01 RA       PIC X(4).
       01 RB       PIC X(4).
       01 RC       PIC X(4).
       01 D1       PIC X.
       01 D2       PIC X.
       01 D3       PIC X.
       01 C1       PIC 9.
       01 C2       PIC 9.
       01 C3       PIC 9.
       01  C1-E PIC X.
       01  C2-E PIC X.
       01  C3-E PIC X.
       PROCEDURE DIVISION.
           MOVE "*" TO D1 D2 D3
           UNSTRING WS-SRC DELIMITED BY "," OR WS-SEMI
               INTO RA DELIMITER IN D1 COUNT IN C1
                    RB DELIMITER IN D2 COUNT IN C2
                    RC DELIMITER IN D3 COUNT IN C3
           END-UNSTRING
           MOVE C1 TO C1-E
           DISPLAY "[" RA "][" D1 "][" C1-E "]"
           MOVE C2 TO C2-E
           DISPLAY "[" RB "][" D2 "][" C2-E "]"
           MOVE C3 TO C3-E
           DISPLAY "[" RC "][" D3 "][" C3-E "]"
           STOP RUN.
