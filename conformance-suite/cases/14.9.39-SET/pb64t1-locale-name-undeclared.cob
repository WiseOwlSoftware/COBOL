*>--- conformance-case
*> id: pb64t1-locale-name-undeclared
*> rules: [SR-14.9.39.3-26, 2014-SR-14.9.35.2-26, 2002-SR-14.8.35.2-25]
*> source-format: free
*>---
      *> ISO 14.9.39.3 SR26: "Locale-name-1 shall be specified in the LOCALE clause of the SPECIAL-NAMES paragraph."
      *> FR is neither a declared locale-name nor a data item - the ONE undeclared-locale-name diagnostic, naming the
      *> citing site: COBOL1664 (kb/Work PB64 T1; DESIGN-locale-facility 7 rule a).
      *> Fails if the program is translated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1UND.
       PROCEDURE DIVISION.
           SET LOCALE LC_COLLATE TO FR.
           STOP RUN.
