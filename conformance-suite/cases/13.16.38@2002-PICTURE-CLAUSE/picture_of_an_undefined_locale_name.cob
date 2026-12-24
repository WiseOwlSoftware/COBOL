      *>--- conformance-case
      *> id: picture_of_an_undefined_locale_name
      *> rules: [2002-SR-13.16.38.2-31]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.2 SR31: "Locale-name-1 shall be specified
      *> in the LOCALE clause in the SPECIAL-NAMES paragraph".
      *> L-NONE is specified nowhere, so the PICTURE clause is
      *> illegal in every implementation. Its accepted form needs a
      *> LOCALE clause, whose literal is the implementor's
      *> (§2002:12.2.6.3 GR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICNLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9 LOCALE IS L-NONE SIZE IS 6.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO E
           DISPLAY "ACCEPTED"
           STOP RUN.
