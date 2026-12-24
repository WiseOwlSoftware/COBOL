      *>--- conformance-case
      *> id: pb4316_locale_is_a_user_word_85
      *> rules: [1985-FMT-VI.6.23.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB4316 - COBOL-85 has no locales and does not reserve LOCALE (§1985:IV.8), so LOCALE may name an index, SET IX
      *>   TO LOCALE is Format 1 of the SET statement (§1985:VI.6.23.2), and the word after it begins the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4316D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY IX LOCALE.
       01 IV PIC 9.
       01 IV-X REDEFINES IV PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE TO 4.
           SET IX TO LOCALE DISPLAY "A".
           SET IX UP BY 1
           SET IV TO IX.
           DISPLAY IV-X.
           SET IX TO LOCALE
           SET IV TO IX.
           DISPLAY IV-X.
           STOP RUN.
