      *>--- conformance-case
      *> id: suite14_special_names_two_levels_down
      *> rules: [GR-12.3.7.4-1, 2014-GR-12.3.6.3-1, 2002-GR-12.2.6.3-1,
      *>    2002-SR-8.4.5-p5, 2014-SR-8.4.5-p5, SR-8.4.6.1-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.3 GR1: "apply to each directly or indirectly
      *> contained source unit"
      *> The outermost program alone has a SPECIAL-NAMES paragraph. The
      *> program two levels down edits with its currency symbol and
      *> decimal comma, and tests its class-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1IJPN6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS QS IS "Q"
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W1IJPN6A2"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1IJPN6A2.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W1IJPN6A3"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1IJPN6A3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC U9,9.
       01 Q PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5,2 TO M
           DISPLAY M
           IF Q IS QS DISPLAY "CLASS KNOWN"
           ELSE DISPLAY "CLASS WRONG" END-IF
           EXIT PROGRAM.
       END PROGRAM W1IJPN6A3.
       END PROGRAM W1IJPN6A2.
       END PROGRAM W1IJPN6A.
