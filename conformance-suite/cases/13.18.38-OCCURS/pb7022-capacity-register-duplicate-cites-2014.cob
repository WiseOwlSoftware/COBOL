*>--- conformance-case
*> id: pb7022-capacity-register-duplicate-cites-2014
*> rules: [SR-13.18.38.3-30, 2014-SR-13.18.38.2-30]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7022 - CAPACITY IN names CAP1, which the program declares as a data item. COBOL 2014 introduced OCCURS DYNAMIC and
*> states the rule as §2014:13.18.38.2 SR30: "Data-name-3 shall not be defined elsewhere in the source element." The refusal
*> (COBOL1523) cites that rule of the edition compiled at, not §2023:13.18.38.3 SR30. Below 2014 the phrase is refused by COBOL0900 alone
*> (EditionPinnedCitationTests.OccursDynamicRules_BelowCobol2014_TheEditionGateAloneSpeaks).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7022K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CAP1 PIC 9.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP1.
       PROCEDURE DIVISION.
           STOP RUN.
