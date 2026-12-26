      *>--- conformance-case
      *> id: strong02_range_in_native_and_in_the_current_locale
      *> rules: [2002-GR-14.6.7-2, 2014-GR-14.7.7-2, GR-14.7.8-2,
      *>    2002-GR-12.2.6.3-7, 2014-GR-12.3.6.3-7, GR-12.3.7.4-7]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.7.8 GR2 (§2014:14.7.7 GR2, §2002:14.6.7 GR2): "When
      *> the IN alphabet-name phrase is specified, the collating
      *> sequence used for range evaluation is the collating sequence
      *> defined by that alphabet." For an alphabet associated with a
      *> locale it is that of "the specific locale associated with that
      *> alphabet-name or, if none, in the current locale", and for the
      *> native one the computer's.
      *> The program collating sequence has the digits from 9 down to
      *> 0. In the native sequence and in every locale 5 is between 4
      *> and 7. A compiler that takes the program collating sequence
      *> for either alphabet finds the range empty and prints OUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RNCL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS DOWN-SEQ.
       SPECIAL-NAMES.
           ALPHABET DOWN-SEQ IS "9876543210"
           ALPHABET NATIVE-SEQ IS NATIVE
           ALPHABET LOCALE-SEQ IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOWER CONSTANT AS "4".
       01 UPPER CONSTANT AS "7".
       01 C PIC X VALUE "5".
       01 NINE PIC X VALUE "9".
       PROCEDURE DIVISION.
       MAIN-P.
           IF NINE < "0"
               DISPLAY "PROGRAM SEQUENCE DOWN"
           ELSE
               DISPLAY "PROGRAM SEQUENCE UP"
           END-IF
           EVALUATE C
               WHEN LOWER THRU UPPER IN NATIVE-SEQ
                   DISPLAY "NATIVE IN"
               WHEN OTHER
                   DISPLAY "NATIVE OUT"
           END-EVALUATE
           EVALUATE C
               WHEN LOWER THRU UPPER IN LOCALE-SEQ
                   DISPLAY "LOCALE IN"
               WHEN OTHER
                   DISPLAY "LOCALE OUT"
           END-EVALUATE
           STOP RUN.
