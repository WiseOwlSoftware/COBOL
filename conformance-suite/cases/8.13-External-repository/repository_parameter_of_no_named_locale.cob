      *>--- conformance-case
      *> id: repository_parameter_of_no_named_locale
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p2, 2014-GR-8.13-p1,
      *>    GR-14.8.2.3.2-L2.2, 2002-SR-14.7.1.2.1-L2.2,
      *>    2014-SR-14.8.1.2.1-L2.2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> files: [C8BRLC.cbl]
      *> compilations: ["C8BRLC.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1 (§2002:8.13 p2, §2014:8.13 p1): the external
      *> repository has "any external locale identification for locales
      *> associated with formal parameters". C8BRLC is compiled first,
      *> with the update asked for; the LOCALE phrase of its parameter
      *> has no locale-name, so the parameter has no such
      *> identification.
      *> Two locale specifications match if "both specify the LOCALE
      *> phrase without a locale-name or both specify the LOCALE phrase
      *> with the same external identification" (§2023:14.8.2.3.2,
      *> §2014:14.8.1.2.1, §2002:14.7.1.2.1). The argument here has no
      *> locale-name either.
      *> The contained program C8BRLK is called with the NESTED phrase:
      *> its parameter and the argument name the same locale, so they
      *> have the same external identification.
      *> The control of repository-parameter-of-a-named-locale.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRLM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LX IS SUITE-LOCALE.
       REPOSITORY.
           PROGRAM C8BRLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WITHOUT-NAME PIC $9.99 LOCALE SIZE IS 12.
       01  WITH-NAME PIC $9.99 LOCALE IS LX SIZE IS 12.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL C8BRLC USING WITHOUT-NAME
           CALL "C8BRLK" AS NESTED USING WITH-NAME
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRLK.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC $9.99 LOCALE IS LX SIZE IS 12.
       PROCEDURE DIVISION USING L.
       SUB-P.
           DISPLAY "CALLED WITH THE SAME LOCALE"
           GOBACK.
       END PROGRAM C8BRLK.
       END PROGRAM C8BRLM.
