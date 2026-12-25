      *>--- conformance-case
      *> id: low_value_in_the_class_clause_1985
      *> rules: [1985-GR-VI.4.5.4-6, 1985-GR-VI.4.5.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR6: LOW-VALUE is the character with the
      *> lowest ordinal position in the program collating sequence,
      *> "except when this figurative constant is specified as a
      *> literal in the SPECIAL-NAMES paragraph". There it is the
      *> lowest of the native sequence (GR7). AL has B first, so
      *> LOW-VALUE in the PROCEDURE DIVISION is B. The class LV of the
      *> literal LOW-VALUE holds the native lowest character, which is
      *> the argument, the LOW-VALUE of a program without a PROGRAM
      *> COLLATING SEQUENCE clause; it does not hold B. Fails if the
      *> constant in the CLASS clause is that of AL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85LVMAI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE LOW-VALUE TO N.
           CALL "S85LVCLS" USING N.
           STOP RUN.
       END PROGRAM S85LVMAI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85LVCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" "A"
           CLASS LV IS LOW-VALUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       LINKAGE SECTION.
       01 N PIC X.
       PROCEDURE DIVISION USING N.
       MAIN-P.
           MOVE LOW-VALUE TO X.
           DISPLAY "LOW-VALUE IS " X.
           IF X IS LV DISPLAY "B IN THE CLASS"
           ELSE DISPLAY "B NOT IN THE CLASS".
           IF N IS LV DISPLAY "NATIVE LOWEST IN THE CLASS"
           ELSE DISPLAY "NATIVE LOWEST NOT IN THE CLASS".
       LAST-P.
           EXIT PROGRAM.
       END PROGRAM S85LVCLS.
