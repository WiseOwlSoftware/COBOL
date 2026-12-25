      *>--- conformance-case
      *> id: set_locale_from_saved_locale
      *> rules: [GR-14.9.39.4-21, GR-14.9.39.4-23, GR-14.9.39.4-26,
      *>    GR-14.9.39.4-27, 2014-GR-14.9.35.3-21, 2014-GR-14.9.35.3-23,
      *>    2014-GR-14.9.35.3-26, 2014-GR-14.9.35.3-27,
      *>    2002-GR-14.8.35.3-18, 2002-GR-14.8.35.3-20,
      *>    2002-GR-14.8.35.3-23, 2002-GR-14.8.35.3-24, DOC-A.4.9-9,
      *>    2014-GR-8.2-p8, 2002-GR-14.5.12.1.5-T14.41,
      *>    2014-GR-14.6.12.1.5-T14.51, GR-14.6.13.1.6-T13.67]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if a saved locale loses a category, if one category sets
      *> the others, or if a pointer that is NULL changes the locale.
      *> The locales L2 and L3 differ from L1 in the date of LOCALE-DATE
      *> and in the order of LOCALE-COMPARE of "i" and "I". SHOW gives
      *> the category in use, L1 or the other one.
      *> §2023:14.9.39.4 GR26 (§2014:14.9.35.3 GR26, §2002:14.8.35.3
      *> GR23): LC_ALL saves the current locale. GR23 (GR23, GR20): a
      *> category is set to that category in the saved locale, here
      *> LC_TIME alone; then LC_ALL sets both.
      *> §2014:8.2 p8: the saved locale can "later be made current by
      *> using another SET statement".
      *> GR27 (GR27, GR24): USER-DEFAULT saves the user default locale,
      *> which is L2 then and L1 when the pointer is used; the current
      *> locale is L1 both times, so saving that one shows.
      *> GR21 (GR21, GR18): with NULL in the pointer
      *> EC-LOCALE-INVALID-PTR is set to exist and the SET is
      *> unsuccessful. The same with the address of the data item D,
      *> which is not NULL and references no saved locale. The same with
      *> USER-DEFAULT in the place of the category: the user default
      *> locale is still L1, which LC_ALL then gets.
       >>TURN EC-LOCALE-INVALID-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOCSV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME
           LOCALE L3 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 PU USAGE POINTER.
       01 D1 PIC X(40).
       01 D PIC X(40).
       01 C1 PIC X.
       01 C PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INVALID-PTR.
       U-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-P.
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-COMPARE("i" "I" L1) TO C1
           SET LOCALE LC_ALL TO L1
           DISPLAY "L1"
           PERFORM SHOW
           SET LOCALE LC_TIME TO L2
           SET LOCALE LC_COLLATE TO L3
           SET P TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO L1
           SET LOCALE LC_TIME TO P
           DISPLAY "LC_TIME OF THE SAVED LOCALE"
           PERFORM SHOW
           SET LOCALE LC_ALL TO P
           DISPLAY "LC_ALL OF THE SAVED LOCALE"
           PERFORM SHOW
           SET LOCALE USER-DEFAULT TO L2
           SET LOCALE LC_ALL TO L1
           SET PU TO LOCALE USER-DEFAULT
           SET LOCALE USER-DEFAULT TO L1
           SET LOCALE LC_TIME TO PU
           DISPLAY "LC_TIME OF THE SAVED USER DEFAULT"
           PERFORM SHOW
           SET P TO NULL
           SET LOCALE LC_ALL TO P
           DISPLAY "AFTER NULL"
           PERFORM SHOW
           SET P TO ADDRESS OF D
           SET LOCALE LC_ALL TO P
           DISPLAY "AFTER THE ADDRESS OF A DATA ITEM"
           PERFORM SHOW
           SET P TO NULL
           SET LOCALE USER-DEFAULT TO P
           SET LOCALE LC_ALL TO USER-DEFAULT
           DISPLAY "THE USER DEFAULT AFTER NULL"
           PERFORM SHOW
           STOP RUN.
       SHOW.
           MOVE FUNCTION LOCALE-DATE("20021231") TO D
           MOVE FUNCTION LOCALE-COMPARE("i" "I") TO C
           IF D = D1 DISPLAY "  DATE L1" ELSE DISPLAY "  DATE OTHER"
           END-IF
           IF C = C1 DISPLAY "  ORDER L1" ELSE DISPLAY "  ORDER OTHER"
           END-IF.
