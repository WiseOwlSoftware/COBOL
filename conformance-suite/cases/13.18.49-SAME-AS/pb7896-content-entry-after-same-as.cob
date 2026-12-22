      *>--- conformance-case
      *> id: pb7896-content-entry-after-same-as
      *> rules: [SR-13.18.49.3-2, 2002-SR-13.16.47.2-2,
      *>    2014-SR-13.18.49.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7896. A refusal: a data description entry that has
      *> the SAME AS clause "shall not be immediately followed by a
      *> subordinate data description entry or level 88 entry"
      *> (§2023:13.18.49.3 SR2; the same rule at 2002 and 2014). The
      *> level 88 entry after B has the content-validation format and
      *> writes no condition-name.
      *> Control: pb7896_content_entry_in_the_type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7896B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 REC.
          05 B SAME AS A.
             88 VALUE 5 IS INVALID.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
