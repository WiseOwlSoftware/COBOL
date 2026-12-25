      *>--- conformance-case
      *> id: suite02_locale_picture_signs
      *> rules: [2002-GR-13.16.38.4-13, 2014-GR-13.18.40.4-13,
      *>    GR-13.18.40.5-13]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR13 (§2014:13.18.40.4 GR13, §2023:13.18.40.5
      *> GR13): "If the symbol '+' is specified, the manner of
      *> representing positive and negative numbers is determined from
      *> the locale."
      *> One picture edits 123 and -123 in two locales. It has no
      *> currency symbol and three digits, so nothing but the sign can
      *> differ. NUMVAL-C and TEST-NUMVAL-C with a locale read a text
      *> by the same category, LC_MONETARY.
      *> Negative: the two locales write a negative number in
      *> different manners (the harness promises it), and each text
      *> gives -123 back in its own locale.
      *> Positive: a locale either has the sign + for a positive
      *> number, and then +123 is an amount of it, or it has none, and
      *> then +123 is no amount. The program asks each locale. The
      *> edited 123 has the + in the first case and not in the second.
      *> A compiler that writes the - of the picture in every locale
      *> prints SAME; one that leaves a sign out, or writes a + the
      *> locale does not have, fails the other lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02LPS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-MONETARY-SIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC +9(3) LOCALE IS L1 SIZE IS 40 USAGE NATIONAL.
       01  E2 PIC +9(3) LOCALE IS L2 SIZE IS 40 USAGE NATIONAL.
       01  X1 PIC N(40).
       01  X2 PIC N(40).
       01  PLUS-TEXT PIC N(4) VALUE N"+123".
       01  V  PIC S9(3).
       01  ASKED PIC S9(3).
       01  K  PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -123 TO E1 E2.
           PERFORM EDITED-P.
           IF X1 = X2
               DISPLAY "NEGATIVE: SAME MANNER"
           ELSE
               DISPLAY "NEGATIVE: THE MANNER OF EACH LOCALE"
           END-IF.
           MOVE FUNCTION NUMVAL-C (X1 LOCALE L1) TO V.
           PERFORM VALUE-P.
           MOVE FUNCTION NUMVAL-C (X2 LOCALE L2) TO V.
           PERFORM VALUE-P.
           MOVE 123 TO E1 E2.
           PERFORM EDITED-P.
           MOVE FUNCTION TEST-NUMVAL-C (PLUS-TEXT LOCALE L1)
               TO ASKED.
           MOVE 0 TO K.
           INSPECT X1 TALLYING K FOR ALL N"+".
           PERFORM POSITIVE-P.
           MOVE FUNCTION NUMVAL-C (X1 LOCALE L1) TO V.
           PERFORM VALUE-P.
           MOVE FUNCTION TEST-NUMVAL-C (PLUS-TEXT LOCALE L2)
               TO ASKED.
           MOVE 0 TO K.
           INSPECT X2 TALLYING K FOR ALL N"+".
           PERFORM POSITIVE-P.
           MOVE FUNCTION NUMVAL-C (X2 LOCALE L2) TO V.
           PERFORM VALUE-P.
           STOP RUN.
       EDITED-P.
           MOVE E1 TO X1.
           MOVE E2 TO X2.
       POSITIVE-P.
           IF (ASKED = 0 AND K = 1) OR (ASKED NOT = 0 AND K = 0)
               DISPLAY "POSITIVE: AS THE LOCALE HAS IT"
           ELSE
               DISPLAY "POSITIVE: NOT AS THE LOCALE HAS IT"
           END-IF.
       VALUE-P.
           EVALUATE V
               WHEN 123 DISPLAY "READ BACK +123"
               WHEN -123 DISPLAY "READ BACK -123"
               WHEN OTHER DISPLAY "READ BACK ANOTHER NUMBER"
           END-EVALUATE.
