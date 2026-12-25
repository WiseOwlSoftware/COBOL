      *>--- conformance-case
      *> id: suite14_locale_picture_current
      *> rules: [GR-13.18.40.5-11, 2014-GR-13.18.40.4-11,
      *>    2002-GR-13.16.38.4-11, GR-13.18.40.5-13,
      *>    2014-GR-13.18.40.4-13, 2002-GR-13.16.38.4-13,
      *>    SR-13.18.40.3-36, 2014-SR-13.18.40.2-33,
      *>    2002-SR-13.16.38.2-30, GR-13.18.40.5-14,
      *>    2014-GR-13.18.40.4-14, 2002-GR-13.16.38.4-14, 2002-GR-13.16.38.3-2, 2014-GR-13.18.40.3-2, GR-13.18.40.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.4 GR11: "When locale-name-1 is specified, the
      *> locale used in editing and de-editing the item is the one
      *> associated with that name by the LOCALE clause in the
      *> SPECIAL-NAMES paragraph; otherwise, the current locale is
      *> used."
      *> §2014:13.18.40.4 GR13: "If the symbol '+' is specified, the
      *> manner of representing positive and negative numbers is
      *> determined from the locale."
      *> §2014:13.18.40.2 SR33: "The currency symbol and the symbol '+'
      *> may be specified only to the left of the decimal point
      *> position." Both stand there in L.
      *> What a locale says is the implementor's, so no edited text is
      *> shown. FUNCTION NUMVAL-C with LOCALE and no name reads a
      *> string by category LC_MONETARY "in the current locale"
      *> (§2014:15.63.2 AR6), the category that locale editing uses. An
      *> item edited by the current locale therefore reads back as its
      *> value, currency string and separators included; one edited by
      *> another locale, or by a fixed picture, need not. For the
      *> negative value the test asks that NUMVAL-C and de-editing
      *> agree, because a locale may give the negative sign no
      *> character. The amount has no decimals, because a locale may
      *> give the decimal separator none. Both steps are made under
      *> the system default and the user default locale; that these two
      *> differ is not promised.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LOCCU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L PIC +$9(6) LOCALE SIZE IS 60.
       01  X PIC X(60).
       01  N PIC S9(6) VALUE 0.
       01  M PIC S9(6) VALUE 0.
       01  W PIC X(7).
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_MONETARY TO SYSTEM-DEFAULT
           MOVE "SYSTEM" TO W
           PERFORM TRY-P
           SET LOCALE LC_MONETARY TO USER-DEFAULT
           MOVE "USER" TO W
           PERFORM TRY-P
           STOP RUN.
       TRY-P.
           MOVE 123456 TO L
           MOVE L TO N
           MOVE L TO X
           COMPUTE M ROUNDED = FUNCTION NUMVAL-C(X LOCALE)
           IF N = 123456
               DISPLAY W " DE-EDITED OK"
           ELSE
               DISPLAY W " DE-EDITED ?"
           END-IF
           IF M = 123456
               DISPLAY W " NUMVAL-C OK"
           ELSE
               DISPLAY W " NUMVAL-C ?"
           END-IF
           MOVE -123456 TO L
           MOVE L TO N
           MOVE L TO X
           COMPUTE M ROUNDED = FUNCTION NUMVAL-C(X LOCALE)
           IF N = M
               DISPLAY W " NEGATIVE AGREES"
           ELSE
               DISPLAY W " NEGATIVE ?"
           END-IF.
