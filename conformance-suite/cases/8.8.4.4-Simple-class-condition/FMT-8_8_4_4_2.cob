      *>--- conformance-case
      *> id: FMT-8_8_4_4_2
      *> rules: [FMT-8.8.4.4.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.4.2 (Simple class condition). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> T9 and T10 leave out the optional word IS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSCOND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEX-DIGIT IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALPHA PIC X(5) VALUE "AB CD".
       01 WS-LOWER PIC X(5) VALUE "abcde".
       01 WS-NUM   PIC X(5) VALUE "12345".
       01 WS-MIXED PIC X(5) VALUE "12A45".
       01 WS-HEX   PIC X(4) VALUE "1F0A".
       PROCEDURE DIVISION.
           IF WS-ALPHA IS ALPHABETIC
              DISPLAY "T1" ELSE DISPLAY "F1" END-IF
           IF WS-ALPHA IS ALPHABETIC-UPPER
              DISPLAY "T2" ELSE DISPLAY "F2" END-IF
           IF WS-LOWER IS ALPHABETIC-UPPER
              DISPLAY "T3" ELSE DISPLAY "F3" END-IF
           IF WS-LOWER IS ALPHABETIC-LOWER
              DISPLAY "T4" ELSE DISPLAY "F4" END-IF
           IF WS-NUM IS NUMERIC
              DISPLAY "T5" ELSE DISPLAY "F5" END-IF
           IF WS-MIXED IS NOT NUMERIC
              DISPLAY "T6" ELSE DISPLAY "F6" END-IF
           IF WS-HEX IS HEX-DIGIT
              DISPLAY "T7" ELSE DISPLAY "F7" END-IF
           IF WS-LOWER IS HEX-DIGIT
              DISPLAY "T8" ELSE DISPLAY "F8" END-IF
           IF WS-NUM NUMERIC
              DISPLAY "T9" ELSE DISPLAY "F9" END-IF
           IF WS-MIXED NOT NUMERIC
              DISPLAY "T10" ELSE DISPLAY "F10" END-IF
           STOP RUN.
