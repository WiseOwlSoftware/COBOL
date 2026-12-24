      *>--- conformance-case
      *> id: default_locales_are_found
      *> rules: [GR-8.2.1-p11, 2014-GR-8.2-p11]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> A WEAK TEST. §2014:8.2 p11: "If the locale is not found during
      *> an operation requiring a locale, the EC-LOCALE-MISSING
      *> exception condition is set to exist and the operation is
      *> unsuccessful", and EC-LOCALE-INVALID is for invalid or
      *> incomplete content.
      *> Only the other side can be shown. The implementor provides at
      *> least one user default locale and one system default locale
      *> (§2014:8.2 p6, p7), so both SET statements find their locale
      *> and neither condition exists. An implementation that never
      *> sets the conditions passes.
      *> Not shown: a locale that is not found. It needs a LOCALE
      *> clause, whose operand is the implementor's (§2014:12.3.6.3
      *> GR5). Nor invalid content, which no statement makes.
       >>TURN EC-LOCALE-MISSING EC-LOCALE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCFOUND.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING
               EC-LOCALE-INVALID.
       D-P.
           DISPLAY "NOT FOUND"
           STOP RUN.
       END DECLARATIVES.
       M-1 SECTION.
       M-P.
           SET LOCALE LC_ALL TO USER-DEFAULT
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           DISPLAY "FOUND"
           STOP RUN.
