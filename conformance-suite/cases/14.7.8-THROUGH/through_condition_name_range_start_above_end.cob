      *>--- conformance-case
      *> id: through_condition_name_range_start_above_end
      *> rules: [GR-14.7.8-2, 2014-GR-14.7.7-2, 2002-GR-14.6.7-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.7.8 GR2 (§2014:14.7.7, §2002:14.6.7), of the ranges of
      *> the VALUE clause and the EVALUATE statement: "When the value of
      *> literal-1 is greater than the value of literal-2 in the
      *> collating sequence in effect at runtime, the EC-RANGE-INVALID
      *> exception condition is set to exist, and, upon completion of
      *> any exception processing, execution proceeds as if the range of
      *> values were empty."
      *> The ranges are those of two condition-names and their alphabet
      *> is that of the current locale, which is not known when the
      *> program is translated. LOCALE-COMPARE shows that 4 collates
      *> before 7 in it, as in every locale. GOOD, 4 THROUGH 7, is true
      *> for 5 and raises nothing. INV, 7 THROUGH 4, is false for 5,
      *> and the last exception status is EC-RANGE-INVALID, a nonfatal
      *> condition.
      *> Fails if the ends are compared for the EVALUATE statement only.
       >>TURN EC-RANGE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504THI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOWER CONSTANT AS "4".
       01 UPPER CONSTANT AS "7".
       01 C PIC X VALUE "5".
          88 GOOD VALUE LOWER THROUGH UPPER IN LOC.
          88 INV VALUE UPPER THROUGH LOWER IN LOC.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LOCALE-COMPARE(LOWER UPPER) = "<"
               DISPLAY "LOWER FIRST"
           END-IF
           IF GOOD
               DISPLAY "GOOD TRUE"
           ELSE
               DISPLAY "GOOD FALSE"
           END-IF
           DISPLAY "[" FUNCTION EXCEPTION-STATUS "]"
           IF INV
               DISPLAY "INV TRUE"
           ELSE
               DISPLAY "INV FALSE"
           END-IF
           DISPLAY "[" FUNCTION EXCEPTION-STATUS "]"
           STOP RUN.
