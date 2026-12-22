      *>--- conformance-case
      *> id: pb5577_validate_picture_locale
      *> rules: [GR-13.18.40.4-19, 2014-GR-13.18.40.3-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.40.4 GR19 (PICTURE format 2): "The PICTURE
      *> clause takes effect during the format validation stage of the
      *> execution of a VALIDATE statement that refers directly or
      *> indirectly to the subject of the entry. The validation is
      *> carried out in accordance with the character classification and
      *> monetary specification in the locale."
      *> M is edited under the en-US locale, so its valid contents are
      *> what editing a value into it gives: the en-US currency sign
      *> before the digit ("$1", the content MOVE 1 leaves). A content
      *> that is no such result ("1$", "X1") is invalid on format and
      *> raises EC-VALIDATE-FORMAT; VALIDATE changes no subject byte.
      *> The locale is named by the implementor (en-US), so the case is
      *> WiseOwl's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1VALW01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 M   PIC $9 LOCALE IS US SIZE IS 2.
       01 RX REDEFINES R PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY " invalid" WITH NO ADVANCING.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE 1 TO M
           PERFORM V
           MOVE "1$" TO RX
           PERFORM V
           MOVE "X1" TO RX
           PERFORM V
           STOP RUN.
       V.
           DISPLAY "[" RX "]" WITH NO ADVANCING
           VALIDATE R
           DISPLAY " [" RX "]".
