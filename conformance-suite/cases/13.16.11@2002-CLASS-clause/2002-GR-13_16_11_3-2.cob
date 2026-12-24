      *>--- conformance-case
      *> id: 2002-GR-13_16_11_3-2
      *> rules: [2002-GR-13.16.11.3-2, 2014-GR-13.18.11.3-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.11.3 GR2 (CLASS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR2:
      *> CLASS takes effect only if the indicator is still valid on
      *> format. F3 is invalid on format, so no content error. The THRU
      *> ranges, though, depend on the native set; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSVAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS DIGS IS "0" "1" "2" "3" "4" "5" "6" "7" "8" "9"
           CLASS LETAM IS "A" "B" "C" "D" "E" "F" "G" "H" "I"
                          "J" "K" "L" "M".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC1.
           05  F1 PIC X(3) CLASS IS DIGS.
       01  REC3.
           05  F3 PIC A(3) CLASS IS LETAM.
       01  ST1C PIC X VALIDATE-STATUS IS "C"
               WHEN ERROR ON CONTENT FOR F1.
       01  ST3C PIC X VALIDATE-STATUS IS "C"
               WHEN ERROR ON CONTENT FOR F3.
       01  ST3F PIC X VALIDATE-STATUS IS "F"
               WHEN ERROR ON FORMAT FOR F3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "12A" TO REC1
           VALIDATE REC1
           IF ST1C = "C"
               DISPLAY "F1 12A CONTENT ERROR"
           ELSE
               DISPLAY "F1 12A NO CONTENT ERROR"
           END-IF
           MOVE "123" TO REC1
           VALIDATE REC1
           IF ST1C = "C"
               DISPLAY "F1 123 CONTENT ERROR"
           ELSE
               DISPLAY "F1 123 NO CONTENT ERROR"
           END-IF
           MOVE "A1Z" TO REC3
           VALIDATE REC3
           IF ST3F = "F"
               DISPLAY "F3 A1Z FORMAT ERROR"
           ELSE
               DISPLAY "F3 A1Z NO FORMAT ERROR"
           END-IF
           IF ST3C = "C"
               DISPLAY "F3 A1Z CONTENT ERROR"
           ELSE
               DISPLAY "F3 A1Z NO CONTENT ERROR"
           END-IF
           STOP RUN.
