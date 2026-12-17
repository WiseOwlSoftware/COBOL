      *>--- conformance-case
      *> id: 2002-GR-12_2_3-1
      *> rules: [2002-GR-12.2.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.3 GR1 (Configuration section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F".
       PROCEDURE DIVISION.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "1A2F".
       01 WS-Y PIC X(4) VALUE "1G2F".
       PROCEDURE DIVISION.
           IF WS-X IS HEXDIG
               DISPLAY "X HEX"
           ELSE
               DISPLAY "X NOT HEX"
           END-IF
           IF WS-Y IS HEXDIG
               DISPLAY "Y HEX"
           ELSE
               DISPLAY "Y NOT HEX"
           END-IF
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
