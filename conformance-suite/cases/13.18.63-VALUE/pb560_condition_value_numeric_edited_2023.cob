*>--- conformance-case
*> id: pb560_condition_value_numeric_edited_2023
*> rules: [SR-13.18.63.3-6, SR-13.18.63.3-7, GR-13.18.63.4-19, GR-14.9.39.4-7]
*> accept: {from: 2023}
*> requires: [A.4.9]
*> source-format: free
*>---
      *> kb/Work PB560 - the NUMERIC-EDITED legs of the ONE level-88 VALUE recipe. A condition-name over a
      *> numeric-edited conditional variable writes the item's EDITED IMAGE as an alphanumeric literal (13.18.63.3
      *> SR7): SR6 admits a numeric literal only in formats 1, 2 and 4, and format 3 is the condition-name VALUE
      *> (kb/Work PB7278; its refusal is pb7278-condition-name-numeric-literal-numeric-edited).
      *>
      *> ISO 14.9.39.4 GR6: the literal "is placed in the conditional variable according to the rules for the
      *> VALUE clause"; 13.18.63.4 GR19: "The characteristics of a condition-name are implicitly those of its
      *> conditional variable"; 8.8.4.5.3 GR3 makes the test true exactly when the stored value is one of the
      *> condition's values. So SET <cond> TO TRUE followed by IF <cond> is an IDENTITY, and every pair below
      *> measures it. Each literal is the image the item displays:
      *>   A  " 10.00" over PIC ZZ9.99.
      *>   B  "   " over PIC ZZ9 BLANK WHEN ZERO: SR8, "the BLANK WHEN ZERO clause has no effect on
      *>      initialization" when the VALUE clause uses an alphanumeric literal, so the image is stored as written.
      *>   C  "1,234" over PIC 9,999.
      *>   D  "  $10.00" over a PICTURE format-2 (LOCALE) item, $Z9.99 SIZE 8: the literal is placed as written, and
      *>      the condition compares the stored characters with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB560-COND-VALUE-2023.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC ZZ9.99.
          88 A-TEN VALUE " 10.00".
       01 WS-B PIC ZZ9 BLANK WHEN ZERO.
          88 B-ZERO VALUE "   ".
       01 WS-C PIC 9,999.
          88 C-1234 VALUE "1,234".
       01 WS-D PIC $Z9.99 LOCALE IS US SIZE IS 8.
          88 D-TEN VALUE "  $10.00".
       PROCEDURE DIVISION.
           SET A-TEN TO TRUE
           DISPLAY "A=[" WS-A "]"
           IF A-TEN DISPLAY "A-TRUE" ELSE DISPLAY "A-FALSE" END-IF
           SET B-ZERO TO TRUE
           DISPLAY "B=[" WS-B "]"
           IF B-ZERO DISPLAY "B-TRUE" ELSE DISPLAY "B-FALSE" END-IF
           SET C-1234 TO TRUE
           DISPLAY "C=[" WS-C "]"
           IF C-1234 DISPLAY "C-TRUE" ELSE DISPLAY "C-FALSE" END-IF
           SET D-TEN TO TRUE
           DISPLAY "D=[" WS-D "]"
           IF D-TEN DISPLAY "D-TRUE" ELSE DISPLAY "D-FALSE" END-IF
           STOP RUN.
