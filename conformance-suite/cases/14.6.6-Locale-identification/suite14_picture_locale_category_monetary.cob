      *>--- conformance-case
      *> id: suite14_picture_locale_category_monetary
      *> rules: [GR-14.6.6-6, 2014-GR-8.2-T1.4, 2002-GR-8.2-T1.4,
      *>    2002-GR-14.5.6-6, 2014-GR-14.6.6-6, GR-8.2.1-T1.4]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 GR6: an item described with LOCALE and a
      *> locale-name is edited by category LC_MONETARY of that locale,
      *> one without a name by that of "the locale current at the time
      *> of editing or de-editing". A names L1, B names L2 and C names
      *> none: C is edited as A while L1 is current and as B while L2
      *> is, and A and C give their number back. The amount has no
      *> fraction, because a locale may have no decimal separator. The
      *> edited texts are the locales' and are not shown; the harness
      *> promises that A and B differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLMONEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC $Z9 LOCALE IS L1 SIZE IS 20.
       01 B PIC $Z9 LOCALE IS L2 SIZE IS 20.
       01 C PIC $Z9 LOCALE SIZE IS 20.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_MONETARY TO L1
           MOVE 12 TO A B C
           IF A NOT = B DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           IF C = A DISPLAY "C AS A" ELSE DISPLAY "C NOT AS A" END-IF
           MOVE 0 TO N
           MOVE C TO N
           IF N = 12 DISPLAY "C DE-EDITED IN L1"
           ELSE DISPLAY "C WRONG IN L1" END-IF
           SET LOCALE LC_MONETARY TO L2
           MOVE 12 TO C
           IF C = B DISPLAY "C AS B" ELSE DISPLAY "C NOT AS B" END-IF
           MOVE 0 TO N
           MOVE A TO N
           IF N = 12 DISPLAY "A DE-EDITED IN L1"
           ELSE DISPLAY "A WRONG" END-IF
           STOP RUN.
