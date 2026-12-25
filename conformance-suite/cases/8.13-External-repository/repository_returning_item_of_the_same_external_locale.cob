      *>--- conformance-case
      *> id: repository_returning_item_of_the_same_external_locale
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p2, 2014-GR-8.13-p1,
      *>    GR-14.8.3.3-L3.1, 2002-SR-14.7.2.2-L3.1,
      *>    2014-SR-14.8.2.2-L3.1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> files: [C8BRLR.cbl]
      *> compilations: ["C8BRLR.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1 (§2002:8.13 p2, §2014:8.13 p1): the external
      *> repository has "any external locale identification for locales
      *> associated with formal parameters or returning items". C8BRLR
      *> is compiled first, with the update asked for; the LOCALE
      *> phrase of its returning item names the locale HERS, which its
      *> SPECIAL-NAMES paragraph associates with the external
      *> identification SUITE-LOCALE.
      *> Two locale specifications match if "both specify the LOCALE
      *> phrase with the same external identification" (§2023:14.8.3.3,
      *> §2014:14.8.2.2, §2002:14.7.2.2). The locale MINE of the
      *> receiving item has the same one, though its
      *> locale-name is another.
      *> Fails if the repository has the locale-name and not the
      *> external identification: the CALL is refused.
      *> The control of the test
      *> repository-returning-item-of-another-external-locale.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R9CRLM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MINE IS SUITE-LOCALE.
       REPOSITORY.
           PROGRAM C8BRLR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AMT PIC $9.99 LOCALE IS MINE SIZE IS 12.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL C8BRLR RETURNING AMT
           STOP RUN.
       END PROGRAM R9CRLM.
