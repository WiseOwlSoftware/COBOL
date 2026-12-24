      *>--- conformance-case
      *> id: 2002-GR-14_5_6-6
      *> rules: [2002-GR-14.5.6-6]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR6: "If a locale-name is not specified, category
      *> LC_MONETARY in the locale current at the time of editing or
      *> de-editing is used". The characters of the edited item are the
      *> locale's and are not displayed. The value is edited into the
      *> item and de-edited from it under one current locale, so it
      *> comes back.
      *> A compiler that edits with the separators and the currency
      *> string of the locale and de-edits with those of the program,
      *> or the reverse, loses the value where the two differ. The form
      *> with a locale-name is not in this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED  PIC $9(6) LOCALE SIZE IS 30.
       01 WS-NUM PIC 9(6) VALUE ZERO.
       01 WS-OUT PIC -(5)9.
       PROCEDURE DIVISION.
           MOVE 1234 TO WS-ED
           MOVE WS-ED TO WS-NUM
           MOVE WS-NUM TO WS-OUT
           DISPLAY WS-OUT
           MOVE 7 TO WS-ED
           MOVE WS-ED TO WS-NUM
           MOVE WS-NUM TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
