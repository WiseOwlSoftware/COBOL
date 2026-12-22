      *>--- conformance-case
      *> id: pb7896-content-entry-after-type
      *> rules: [SR-13.18.57.3-2, 2002-SR-13.16.55.2-2,
      *>    2014-SR-13.18.57.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7896. A refusal: "A data description entry in which
      *> a TYPE clause is specified shall not be followed immediately
      *> by a subordinate data description entry or a level 88 entry."
      *> (§2023:13.18.57.3 SR2; §2002:13.16.55.2 SR2 and
      *> §2014:13.18.57.2 SR2 say the same.) The level 88 entry after A
      *> has the content-validation format and writes no
      *> condition-name.
      *> Control: pb7896_content_entry_in_the_type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7896A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA TYPEDEF PIC 9.
       01 REC.
          05 A TYPE TA.
             88 VALUE 5 IS INVALID.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
