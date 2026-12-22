      *>--- conformance-case
      *> id: pb6162_currency_case_partner_refused
      *> rules: [SR-13.18.40.3-2, SR-13.18.40.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6162. Under CURRENCY SIGN IS "é", the PICTURE
      *> É9.99 is refused at COBOL-85: 'É' is neither the currency
      *> symbol nor a PICTURE symbol, because the edition does not
      *> make it equivalent to 'é': "All other lowercase letters are
      *> not equivalent to their corresponding uppercase
      *> representations" (§1985:VI.5.9.3 SR3). From 2002 both are
      *> extended letters and one symbol
      *> (pb7765_currency_extended_letter_case).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6162R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "é".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-UP PIC É9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
