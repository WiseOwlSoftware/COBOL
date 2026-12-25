      *>--- conformance-case
      *> id: strong14_locale_switch_during_a_sort
      *> rules: [GR-14.6.6-5, 2014-GR-14.6.6-5, 2002-GR-14.5.6-5]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 GR5: "A locale switch during execution of a SORT
      *> or MERGE statement has no effect on the processing of that
      *> SORT or MERGE statement." The two locales put the letters i
      *> and I in different orders. The first SORT starts in L1 and its
      *> input procedure switches to L2; the second starts in L2 and
      *> switches to L1. Each result stays in the order of the locale
      *> the SORT started in. An order taken at the end of the input
      *> procedure prints IN THE ORDER OF THE OTHER LOCALE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LSDS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC-SEQ FOR ALPHANUMERIC IS LOCALE
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-COLLATE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "S14LSDS".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-R PIC X.
       WORKING-STORAGE SECTION.
       01 PASS PIC X VALUE "1".
       01 ORDER-1 PIC X.
       01 ORDER-2 PIC X.
       01 A PIC X.
       01 B PIC X.
       01 C PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-COMPARE ("i" "I" L1) TO ORDER-1
           MOVE FUNCTION LOCALE-COMPARE ("i" "I" L2) TO ORDER-2
           IF ORDER-1 NOT = ORDER-2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           SET LOCALE LC_COLLATE TO L1
           PERFORM SORT-P
           SET LOCALE LC_COLLATE TO L1
           MOVE FUNCTION LOCALE-COMPARE (A B) TO C
           PERFORM SHOW-P
           MOVE "2" TO PASS
           SET LOCALE LC_COLLATE TO L2
           PERFORM SORT-P
           SET LOCALE LC_COLLATE TO L2
           MOVE FUNCTION LOCALE-COMPARE (A B) TO C
           PERFORM SHOW-P
           STOP RUN.
       SORT-P.
           SORT SW ON ASCENDING KEY SW-R
               COLLATING SEQUENCE IS LOC-SEQ
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
       SHOW-P.
           IF C = "<"
               DISPLAY "IN THE ORDER OF THE LOCALE AT THE START"
           ELSE
               DISPLAY "IN THE ORDER OF THE OTHER LOCALE"
           END-IF.
       IN-P.
           MOVE "i" TO SW-R
           RELEASE SW-R
           IF PASS = "1"
               SET LOCALE LC_COLLATE TO L2
           ELSE
               SET LOCALE LC_COLLATE TO L1
           END-IF
           MOVE "I" TO SW-R
           RELEASE SW-R.
       OUT-P.
           MOVE SPACE TO A
           MOVE SPACE TO B
           RETURN SW INTO A AT END DISPLAY "NO RECORD 1" END-RETURN
           RETURN SW INTO B AT END DISPLAY "NO RECORD 2" END-RETURN.
