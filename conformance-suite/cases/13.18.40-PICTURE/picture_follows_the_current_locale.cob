      *>--- conformance-case
      *> id: picture_follows_the_current_locale
      *> rules: [GR-13.18.40.5-11, 2014-GR-13.18.40.4-11,
      *>    2002-GR-13.16.38.4-11, GR-13.18.40.5-9,
      *>    2014-GR-13.18.40.4-9, 2002-GR-13.16.38.4-9,
      *>    GR-13.18.40.5-12, 2014-GR-13.18.40.4-12,
      *>    2002-GR-13.16.38.4-12]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.5 GR11 (§2014:13.18.40.4 GR11,
      *> §2002:13.16.38.4 GR11): "When locale-name-1 is specified, the
      *> locale used in editing and de-editing the item is the one
      *> associated with that name by the LOCALE clause in the
      *> SPECIAL-NAMES paragraph; otherwise, the current locale is
      *> used."
      *> A names the first locale, B the second, and C none. The
      *> program makes each of the two the current locale in turn. The
      *> harness promises that neither locale takes the other's text of
      *> 1234567.89, so A and B differ, and a text is read back as
      *> 1234567.89 only by the locale that wrote it.
      *> C has the text of the locale that is current, and is read back
      *> by it. A and B keep the text of their own locale and are read
      *> back by it, whatever locale is current.
      *> Fails if C is edited or de-edited by one locale throughout, be
      *> it the one the run unit begins with, or if A or B follows the
      *> current locale.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICCURL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC Z(6)9.99 LOCALE L1 SIZE 40 USAGE NATIONAL.
       01  B PIC Z(6)9.99 LOCALE L2 SIZE 40 USAGE NATIONAL.
       01  C PIC Z(6)9.99 LOCALE SIZE 40 USAGE NATIONAL.
       01  T-A PIC N(40).
       01  T-B PIC N(40).
       01  T-C PIC N(40).
       01  FIRST-A PIC N(40).
       01  FIRST-B PIC N(40).
       01  V-A PIC 9(7)V99.
       01  V-B PIC 9(7)V99.
       01  V-C PIC 9(7)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_MONETARY TO L2.
           DISPLAY "THE SECOND LOCALE IS CURRENT".
           PERFORM EDIT-P.
           MOVE T-A TO FIRST-A.
           MOVE T-B TO FIRST-B.
           SET LOCALE LC_MONETARY TO L1.
           DISPLAY "THE FIRST LOCALE IS CURRENT".
           PERFORM EDIT-P.
           IF T-A = FIRST-A AND T-B = FIRST-B
               DISPLAY "A AND B KEEP THEIR TEXTS"
           ELSE
               DISPLAY "A OR B HAS ANOTHER TEXT"
           END-IF.
           STOP RUN.
       EDIT-P.
           MOVE 0 TO V-A V-B V-C.
           MOVE 1234567.89 TO A B C.
           MOVE A TO T-A.
           MOVE B TO T-B.
           MOVE C TO T-C.
           EVALUATE TRUE
               WHEN T-A = T-B DISPLAY "THE LOCALES AGREE"
               WHEN T-C = T-A DISPLAY "C HAS THE TEXT OF THE FIRST"
               WHEN T-C = T-B DISPLAY "C HAS THE TEXT OF THE SECOND"
               WHEN OTHER DISPLAY "C HAS ANOTHER TEXT"
           END-EVALUATE.
           MOVE C TO V-C.
           IF V-C = 1234567.89
               DISPLAY "C IS READ BACK"
           ELSE
               DISPLAY "C HAS ANOTHER VALUE"
           END-IF.
           MOVE A TO V-A.
           MOVE B TO V-B.
           IF V-A = 1234567.89 AND V-B = 1234567.89
               DISPLAY "A AND B ARE READ BACK"
           ELSE
               DISPLAY "A OR B HAS ANOTHER VALUE"
           END-IF.
