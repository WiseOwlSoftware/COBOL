      *>--- conformance-case
      *> id: repository-parameter-of-a-named-locale
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p2, 2014-GR-8.13-p1,
      *>    GR-14.8.2.3.2-L2.2, 2002-SR-14.7.1.2.1-L2.2,
      *>    2014-SR-14.8.1.2.1-L2.2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the rule among its rules of conformance"}
      *> control: repository_parameter_of_no_named_locale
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
      *> §2014:14.8.1.2.1, §2002:14.7.1.2.1). The argument here names
      *> the locale LX.
      *> Fails if the repository has the LOCALE phrase without that
      *> fact: the CALL is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRLN.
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
<<         CALL C8BRLC USING WITH-NAME
           STOP RUN.
       END PROGRAM C8BRLN.
