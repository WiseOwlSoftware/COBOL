      *>--- conformance-case
      *> id: pb5577-present-when-strong-group
      *> rules: [SR-13.18.41.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.41.3 SR1 (§2002:13.16.39.2 SR1): "The PRESENT
      *> WHEN clause shall not be specified for a strongly-typed group
      *> item or any item subordinate to a strongly-typed group item."
      *> S-F is subordinate to the strongly-typed group S-REC, and S-G
      *> is the strongly-typed group itself: each is refused
      *> (COBOL9097) whether or not a VALIDATE statement reaches it.
      *> NOT PORTABLE: it holds two violations, and S-G breaks another
      *> rule too, no PRESENT WHEN clause at level 1 (§2014:13.16.2
      *> SR20), so a diagnostic at one line says nothing of the other.
      *> The portable tests are suite14-present-when-strong-group and
      *> suite14-present-when-strong-subordinate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577PS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W             PIC 9 VALUE 1.
       01  S-REC TYPEDEF STRONG.
           05  S-F       PIC X PRESENT WHEN W = 1.
       01  S-G TYPE S-REC PRESENT WHEN W = 1.
       PROCEDURE DIVISION.
           STOP RUN.
