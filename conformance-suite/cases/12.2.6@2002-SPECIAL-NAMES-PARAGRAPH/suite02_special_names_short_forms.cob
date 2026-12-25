      *>--- conformance-case
      *> id: suite02_special_names_short_forms
      *> rules: [2002-FMT-12.2.6.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.1: the switch-name entry has a mnemonic-name with
      *> ON STATUS, OFF STATUS, both or neither, or one of the two
      *> without a mnemonic-name; IS and STATUS, and WITH before
      *> PICTURE SYMBOL, are optional words.
      *> R7ASN1 writes ON alone without STATUS and IS, R7ASN2 leaves IS
      *> out before the mnemonic-name and writes OFF alone, R7ASN3 has
      *> a mnemonic-name only, R7ASN4 none. The status R7ASN4 finds is
      *> not known (§2002:12.2.6.3 GR4: the scope of the switch is the
      *> implementor's), but it is on or off. The currency string EUR
      *> is edited for the symbol U.
      *> Fails if a form is refused, or if a condition-name is not true
      *> for the status it is associated with.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ASN1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW1 ON S1-ON
           CURRENCY "EUR" PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AMT PIC U99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW1 TO ON
           IF S1-ON DISPLAY "1 ON" ELSE DISPLAY "1 NOT ON" END-IF
           SET SW1 TO OFF
           IF S1-ON DISPLAY "1 ON" ELSE DISPLAY "1 NOT ON" END-IF
           MOVE 12 TO AMT
           DISPLAY AMT
           CALL "R7ASN2"
           CALL "R7ASN3"
           CALL "R7ASN4"
           STOP RUN.
       END PROGRAM R7ASN1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ASN2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH SW2 OFF S2-OFF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW2 TO ON
           IF S2-OFF DISPLAY "2 OFF" ELSE DISPLAY "2 NOT OFF" END-IF
           SET SW2 TO OFF
           IF S2-OFF DISPLAY "2 OFF" ELSE DISPLAY "2 NOT OFF" END-IF
           GOBACK.
       END PROGRAM R7ASN2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ASN3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW3.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW3 TO ON
           DISPLAY "3 SET"
           GOBACK.
       END PROGRAM R7ASN3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ASN4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH ON STATUS IS S4-ON OFF STATUS IS S4-OFF.
       PROCEDURE DIVISION.
       MAIN-P.
           IF S4-ON OR S4-OFF DISPLAY "4 ONE OF THEM" END-IF
           IF S4-ON AND S4-OFF DISPLAY "4 BOTH" END-IF
           GOBACK.
       END PROGRAM R7ASN4.
