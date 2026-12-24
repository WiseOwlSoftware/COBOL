      *>--- conformance-case
      *> id: set_locale_to_another_locale
      *> rules: [2002-GR-14.8.35.3-19, 2002-GR-14.8.35.3-20,
      *>    2002-GR-14.8.35.3-22, 2014-GR-14.9.35.3-22,
      *>    2014-GR-14.9.35.3-23, 2014-GR-14.9.35.3-25]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.3 GR19: "If USER-DEFAULT immediately follows
      *> the keyword LOCALE, the user default locale is set to the
      *> locale identified by the second operand." GR20 sets the
      *> current runtime locale for the category to that category "in
      *> the saved locale identified by locale-name-1" (a), "in the
      *> user default locale" (b) or "in the system default locale"
      *> (c). GR22: "Each locale category specified remains in effect
      *> for the duration of the run unit or until another SET
      *> statement specifying that category is processed."
      *> A date shows the locale that is current for LC_TIME. D1 and
      *> D2 are the dates of L1 and L2, named as arguments, which the
      *> harness promises are different. DS is the date of the system
      *> default. Each line names the one of them the current date
      *> equals, asked in the order the line expects.
      *> A: GR20 a, LC_TIME from L2. B: GR19 alone changes the user
      *> default and not the current locale. C: GR20 b, LC_TIME from
      *> the user default, now L1. D: GR19 again, with L2. E: GR20 c.
      *> Before it both LC_TIME and the user default are of the one of
      *> L1 and L2 that does not write the date as the system default
      *> does; at most one of them does, since they differ. F and G:
      *> GR22, LC_TIME stays L2 while another category is set, in a
      *> program called and after its return. H: the next SET of
      *> LC_TIME ends it.
      *> Fails if a SET that line A, C, D, E or H follows is ignored,
      *> or if TO SYSTEM-DEFAULT takes the user default (line E).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOCB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(40).
       01 D2 PIC X(40).
       01 DS PIC X(40).
       01 D-NOW PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE ("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-DATE ("20021231" L2) TO D2
           IF D1 = D2 DISPLAY "THE LOCALES AGREE" END-IF
           SET LOCALE LC_TIME TO SYSTEM-DEFAULT
           MOVE FUNCTION LOCALE-DATE ("20021231") TO DS
           SET LOCALE LC_TIME TO L1
           SET LOCALE LC_TIME TO L2
           PERFORM GET-DATE
           IF D-NOW = D2 DISPLAY "A L2" ELSE DISPLAY "A WRONG" END-IF
           SET LOCALE USER-DEFAULT TO L1
           PERFORM GET-DATE
           IF D-NOW = D2 DISPLAY "B L2" ELSE DISPLAY "B WRONG" END-IF
           SET LOCALE LC_TIME TO USER-DEFAULT
           PERFORM GET-DATE
           IF D-NOW = D1 DISPLAY "C L1" ELSE DISPLAY "C WRONG" END-IF
           SET LOCALE USER-DEFAULT TO L2
           SET LOCALE LC_TIME TO USER-DEFAULT
           PERFORM GET-DATE
           IF D-NOW = D2 DISPLAY "D L2" ELSE DISPLAY "D WRONG" END-IF
           IF D2 = DS
               SET LOCALE USER-DEFAULT TO L1
               SET LOCALE LC_TIME TO L1
           END-IF
           PERFORM GET-DATE
           IF D-NOW = DS DISPLAY "NOT READY FOR E" END-IF
           SET LOCALE LC_TIME TO SYSTEM-DEFAULT
           PERFORM GET-DATE
           IF D-NOW = DS DISPLAY "E SYSTEM"
           ELSE DISPLAY "E WRONG" END-IF
           SET LOCALE LC_TIME TO L2
           SET LOCALE LC_COLLATE TO L1
           CALL "SETLOCC" USING D2
           PERFORM GET-DATE
           IF D-NOW = D2 DISPLAY "G L2" ELSE DISPLAY "G WRONG" END-IF
           SET LOCALE LC_TIME TO L1
           PERFORM GET-DATE
           IF D-NOW = D1 DISPLAY "H L1" ELSE DISPLAY "H WRONG" END-IF
           STOP RUN.
       GET-DATE.
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D-NOW.
       END PROGRAM SETLOCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D-IN PIC X(40).
       LINKAGE SECTION.
       01 D2 PIC X(40).
       PROCEDURE DIVISION USING D2.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D-IN
           IF D-IN = D2 DISPLAY "F L2" ELSE DISPLAY "F WRONG" END-IF
           GOBACK.
       END PROGRAM SETLOCC.
