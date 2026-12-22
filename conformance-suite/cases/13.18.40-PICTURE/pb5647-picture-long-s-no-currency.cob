      *>--- conformance-case
      *> id: pb5647-picture-long-s-no-currency
      *> rules: [SR-13.18.40.3-2, SR-13.18.40.3-3, 2014-SR-13.18.40.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A PICTURE that writes LATIN SMALL LETTER LONG S (U+017F) with no currency clause. The picture symbols fold as basic
      *> letters do, "folding from uppercase to lowercase in accordance with the case mapping described in Annex C"
      *> (§2023:13.18.40.3 SR3 over §2023:8.1.3.2 GR3; §2014:13.18.40.2 SR3), and neither that list nor Annex D of 2002
      *> pairs U+017F with S; 1985 folds the letters a to z (§1985:VI.5.9.3 SR3). So it is no S and no picture symbol, and
      *> the PICTURE is refused at every edition (kb/Work PB5647, PB7765). A host whose upper case of U+017F is S reads S9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5647N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC ſ9 VALUE -5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY N1
           STOP RUN.
