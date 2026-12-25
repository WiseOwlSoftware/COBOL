      *>--- conformance-case
      *> id: set_locale_user_default_and_category
      *> rules: [SR-14.9.39.3-28, GR-14.9.39.4-22, GR-14.9.39.4-23,
      *>    GR-14.9.39.4-26, GR-14.9.39.4-27, 2002-SR-14.8.35.2-27,
      *>    2002-GR-14.8.35.3-19, 2002-GR-14.8.35.3-20,
      *>    2014-SR-14.9.35.2-28, 2014-GR-14.9.35.3-22,
      *>    2014-GR-14.9.35.3-23, 2002-GR-14.8.35.3-23,
      *>    2014-GR-14.9.35.3-26, 2002-GR-14.8.35.3-24,
      *>    2014-GR-14.9.35.3-27]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR22: "If USER-DEFAULT immediately follows the
      *> keyword LOCALE, the user default locale is set to the locale
      *> identified by the second operand." GR23 sets the current
      *> locale for a category from a saved locale (a), from the user
      *> default locale (b) or from the system default locale (c).
      *> SR28: the receiver of a save is "an elementary data item of
      *> category data-pointer".
      *>
      *> No locale is named, so the program holds under every
      *> implementor's two default locales. A date in the d_fmt of the
      *> current LC_TIME shows which locale is current, compared only
      *> with a date shown under the same locale. D-USR is the user
      *> default's (§2014:8.2: the current locale "is set to the user
      *> default locale" when the run unit starts), D-SYS the system
      *> default's.
      *>
      *> A: the saved user default, made current by identifier-10
      *> (GR23a). B: the user default is now the system default (GR22),
      *> and LC_TIME is set from it (GR23b). C: the user default is put
      *> back and read again. D: the system default (GR23c) once more.
      *> Where the two defaults format a date alike the four lines
      *> still hold; where they differ, each wrong transfer shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P-USR USAGE POINTER.
       01  P-SYS USAGE POINTER.
       01  D-USR PIC X(60).
       01  D-SYS PIC X(60).
       01  D-NOW PIC X(60).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE ("20140315") TO D-USR.
           SET P-USR TO LOCALE USER-DEFAULT.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT.
           MOVE FUNCTION LOCALE-DATE ("20140315") TO D-SYS.
           SET P-SYS TO LOCALE LC_ALL.
           SET LOCALE LC_ALL TO P-USR.
           PERFORM GET-DATE.
           IF D-NOW = D-USR DISPLAY "A OK" ELSE DISPLAY "A WRONG".
           SET LOCALE USER-DEFAULT TO P-SYS.
           SET LOCALE LC_TIME TO USER-DEFAULT.
           PERFORM GET-DATE.
           IF D-NOW = D-SYS DISPLAY "B OK" ELSE DISPLAY "B WRONG".
           SET LOCALE USER-DEFAULT TO P-USR.
           SET LOCALE LC_TIME TO USER-DEFAULT.
           PERFORM GET-DATE.
           IF D-NOW = D-USR DISPLAY "C OK" ELSE DISPLAY "C WRONG".
           SET LOCALE LC_TIME TO SYSTEM-DEFAULT.
           PERFORM GET-DATE.
           IF D-NOW = D-SYS DISPLAY "D OK" ELSE DISPLAY "D WRONG".
           STOP RUN.
       GET-DATE.
           MOVE FUNCTION LOCALE-DATE ("20140315") TO D-NOW.
