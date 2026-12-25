      *>--- conformance-case
      *> id: strong14_sort_by_the_program_sequence_of_a_locale
      *> rules: [GR-14.6.6-4, 2014-GR-14.6.6-4, 2002-GR-14.5.6-4]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 GR4: "If an alphabet-name specified in the
      *> PROGRAM COLLATING SEQUENCE clause of the OBJECT-COMPUTER
      *> paragraph is associated with a locale, category LC_COLLATE in
      *> the associated locale is used for comparisons and ordering".
      *> The two locales put the letters i and I in different orders. A
      *> SORT without a COLLATING SEQUENCE phrase takes the program's
      *> sequence: each run is in the order that LOCALE-COMPARE gives
      *> in the locale current for it, so the first record differs
      *> between the runs. The order of the character codes would give
      *> the same record twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SPSL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-SEQ.
       SPECIAL-NAMES.
           ALPHABET LOC-SEQ IS LOCALE
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-COLLATE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "S14SPSL".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-R PIC X.
       WORKING-STORAGE SECTION.
       01 FIRST-1 PIC X.
       01 FIRST-2 PIC X.
       01 A PIC X.
       01 B PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_COLLATE TO L1
           PERFORM SORT-P
           MOVE A TO FIRST-1
           SET LOCALE LC_COLLATE TO L2
           PERFORM SORT-P
           MOVE A TO FIRST-2
           IF FIRST-1 NOT = FIRST-2 DISPLAY "THE ORDERS DIFFER"
           ELSE DISPLAY "THE ORDERS AGREE" END-IF
           STOP RUN.
       SORT-P.
           SORT SW ON ASCENDING KEY SW-R
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           IF FUNCTION LOCALE-COMPARE (A B) = "<"
               DISPLAY "IN THE ORDER OF THE LOCALE"
           ELSE
               DISPLAY "IN ANOTHER ORDER"
           END-IF.
       IN-P.
           MOVE "i" TO SW-R
           RELEASE SW-R
           MOVE "I" TO SW-R
           RELEASE SW-R.
       OUT-P.
           MOVE SPACE TO A
           MOVE SPACE TO B
           RETURN SW INTO A AT END DISPLAY "NO RECORD 1" END-RETURN
           RETURN SW INTO B AT END DISPLAY "NO RECORD 2" END-RETURN.
