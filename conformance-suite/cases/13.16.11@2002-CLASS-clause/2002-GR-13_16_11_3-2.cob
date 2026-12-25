      *>--- conformance-case
      *> id: 2002-GR-13_16_11_3-2
      *> rules: [2002-GR-13.16.11.3-2, 2014-GR-13.18.11.3-2,
      *>    GR-13.18.11.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.11.3 GR2 (§2014:13.18.11.3 GR2, §2023:13.18.11.4
      *> GR2): "the CLASS clause takes effect only if the item's
      *> associated internal indicator is still set to its initial valid
      *> value, indicating that no errors occurred during the format
      *> validation stage." F1 is valid on format, and its content is of
      *> the class DIGS or not. F3 with A1Z is invalid on format, so
      *> CLASS does not take effect: there is no content error, though 1
      *> and Z are not in the class LETAM.
      *> Fails if the CLASS clause is applied to an item that is already
      *> invalid on format.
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
