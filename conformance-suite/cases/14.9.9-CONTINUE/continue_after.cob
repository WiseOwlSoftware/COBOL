*>--- conformance-case
*> id: continue_after
*> rules: [SR-14.9.9.3-2,
*>    GR-14.9.9.4-1,
*>    FMT-14.9.9.2,
*>    GR-14.9.9.1-p1,
*>    SR-8.10-T3.12,
*>    GR-14.6.13.1.6-T13.17,
*>    GR-14.6.13.1.6-p1]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
      *> CONTINUE AFTER arithmetic-expression SECONDS (ISO §2023:14.9.9, COBOL-2023): a timed pause. A negative interval
      *> is forced to 0 (GR1a) and, when EC-CONTINUE-LESS-THAN-ZERO checking is enabled, sets that nonfatal
      *> exception (GR1b) then continues. Observed via FUNCTION EXCEPTION-STATUS (a 31-char left-justified name).
      *> SECONDS is a keyword in the CONTINUE statement alone (§2023:8.10), so a data item may have that name: in
      *> CONTINUE AFTER SECONDS SECONDS the first word is the item, 0, and the second the keyword. Fails if the word
      *> after AFTER is always the keyword (no operand), or if the second is taken as the item once one is declared.
      *> Zero is not less than zero, so AFTER 0 sets no condition though checking is enabled.
      >>TURN EC-CONTINUE-LESS-THAN-ZERO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONT-AFTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9 VALUE -3.
       01 SECONDS PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A".
           CONTINUE AFTER 0 SECONDS.
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "ZERO: NO CONDITION"
           ELSE
               DISPLAY "ZERO: A CONDITION"
           END-IF.
           DISPLAY "B".
           CONTINUE AFTER WS-N SECONDS.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS.
           CONTINUE AFTER SECONDS SECONDS.
           DISPLAY "C".
           STOP RUN.
