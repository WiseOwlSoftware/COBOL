      *>--- conformance-case
      *> id: strong14_range_in_the_alphabet_of_a_locale
      *> rules: [GR-14.7.8-2, 2014-GR-14.7.7-2, 2002-GR-14.6.7-2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.7.8 GR2 (§2014:14.7.7, §2002:14.6.7): "When the
      *> alphabet-name is associated with a locale, the range of values
      *> is determined from locale category LC_COLLATE in the specific
      *> locale associated with that alphabet-name"; when the first
      *> value collates after the second, "execution proceeds as if the
      *> range of values were empty". The two locales put i and I in
      *> opposite orders. The range "i" THRU "I" therefore holds both
      *> letters in one of them and is empty in the other. FUNCTION
      *> LOCALE-COMPARE of the two letters in the same locale says
      *> which. A range taken from any one collating sequence is the
      *> same for both alphabets, so one of the four lines is WRONG.
      *> AL-C is associated with no locale-name: its range is
      *> determined "if none, in the current locale". SET LOCALE makes
      *> each of the two locales the current one in turn, and the same
      *> two values are looked up. A compiler that uses the native
      *> sequence for AL-C gives one answer for both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-1 IS LOCALE L-1
           ALPHABET AL-2 IS LOCALE L-2
           ALPHABET AL-C IS LOCALE
           LOCALE L-1 IS SUITE-LOCALE
           LOCALE L-2 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X.
       01 C-LOW PIC X VALUE "i".
       01 C-HIGH PIC X VALUE "I".
       01 HELD PIC X.
       01 WANTED PIC X.
       01 N-HELD PIC 9 VALUE 0.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LOCALE-COMPARE(C-LOW C-HIGH L-1) = ">"
               MOVE "N" TO WANTED
           ELSE
               MOVE "Y" TO WANTED
           END-IF
           MOVE "i" TO C
           PERFORM LOOK-1
           MOVE "I" TO C
           PERFORM LOOK-1
           IF FUNCTION LOCALE-COMPARE(C-LOW C-HIGH L-2) = ">"
               MOVE "N" TO WANTED
           ELSE
               MOVE "Y" TO WANTED
           END-IF
           MOVE "i" TO C
           PERFORM LOOK-2
           MOVE "I" TO C
           PERFORM LOOK-2
           SET LOCALE LC_COLLATE TO L-1
           IF FUNCTION LOCALE-COMPARE(C-LOW C-HIGH L-1) = ">"
               MOVE "N" TO WANTED
           ELSE
               MOVE "Y" TO WANTED
           END-IF
           MOVE "i" TO C
           PERFORM LOOK-C
           MOVE "I" TO C
           PERFORM LOOK-C
           SET LOCALE LC_COLLATE TO L-2
           IF FUNCTION LOCALE-COMPARE(C-LOW C-HIGH L-2) = ">"
               MOVE "N" TO WANTED
           ELSE
               MOVE "Y" TO WANTED
           END-IF
           MOVE "i" TO C
           PERFORM LOOK-C
           MOVE "I" TO C
           PERFORM LOOK-C
           MOVE N-HELD TO E
           DISPLAY "IN A RANGE " E
           STOP RUN.
       LOOK-1.
           EVALUATE C
               WHEN C-LOW THRU C-HIGH IN AL-1 MOVE "Y" TO HELD
               WHEN OTHER MOVE "N" TO HELD
           END-EVALUATE
           PERFORM COMPARE-P.
       LOOK-2.
           EVALUATE C
               WHEN C-LOW THRU C-HIGH IN AL-2 MOVE "Y" TO HELD
               WHEN OTHER MOVE "N" TO HELD
           END-EVALUATE
           PERFORM COMPARE-P.
       LOOK-C.
           EVALUATE C
               WHEN C-LOW THRU C-HIGH IN AL-C MOVE "Y" TO HELD
               WHEN OTHER MOVE "N" TO HELD
           END-EVALUATE
           PERFORM COMPARE-P.
       COMPARE-P.
           IF HELD = WANTED DISPLAY "RIGHT" ELSE DISPLAY "WRONG" END-IF
           IF HELD = "Y" ADD 1 TO N-HELD END-IF.
