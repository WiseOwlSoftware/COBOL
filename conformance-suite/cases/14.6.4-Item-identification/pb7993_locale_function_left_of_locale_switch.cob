      *>--- conformance-case
      *> id: pb7993_locale_function_left_of_locale_switch
      *> rules: [GR-14.6.4-1, GR-14.6.4-7, 2014-GR-14.6.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.6.4 (§2002:14.5.4, §2014:14.6.4): locale
      *> identification is the first step of an identifier's item
      *> identification, and "the identifiers within a statement are
      *> evaluated in left to right order as the first operation of
      *> the execution of that statement".
      *> LOCALE-DATE reads the current locale of the category LC_TIME.
      *> P7993L sets that category to de-DE and returns "!".
      *> DERIVATION. The two locales write the date 2002-12-31 in two
      *> ways (month and day change places), so the values D-USA
      *> and D-GER that MOVE stores differ. In the STRING statement the
      *> reference to the left of P7993L is evaluated in en-US, the one
      *> to its right in de-DE: it sends D-USA, "!" and D-GER.
      *> WHY IT CAN FAIL. A function that reads the current locale
      *> after the switch to its right gives D-GER twice
      *> (kb/Work PB7993).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7993L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       M-P.
           SET LOCALE LC_TIME TO GER
           MOVE "!" TO R
           GOBACK.
       END FUNCTION P7993L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7993LOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE USA IS "en-US"
           LOCALE GER IS "de-DE".
       REPOSITORY.
           FUNCTION P7993L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D-USA PIC X(20).
       01 D-GER PIC X(20).
       01 S1 PIC X(60).
       01 S2 PIC X(60).
       PROCEDURE DIVISION.
       M-P.
           SET LOCALE LC_TIME TO GER
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D-GER
           SET LOCALE LC_TIME TO USA
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D-USA
           IF D-USA NOT = D-GER DISPLAY "LOCALES DIFFER" END-IF
           MOVE SPACES TO S1 S2
           STRING D-USA DELIMITED BY SPACE "!" DELIMITED BY SIZE
               D-GER DELIMITED BY SPACE INTO S1
           STRING FUNCTION LOCALE-DATE ("20021231") DELIMITED BY SPACE
               FUNCTION P7993L DELIMITED BY SIZE
               FUNCTION LOCALE-DATE ("20021231") DELIMITED BY SPACE
               INTO S2
           IF S1 = S2 DISPLAY "STRING OK"
             ELSE DISPLAY "STRING WRONG" END-IF
           STOP RUN.
       END PROGRAM P7993LOC.
