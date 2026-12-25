      *>--- conformance-case
      *> id: GR-8_2_1-p9
      *> rules: [GR-8.2.1-p9]
      *> flag: {kind: syntax, at: {from: 2002}, why: "no general format of
      *>    SET has SYSTEM-DEFAULT in the place of the locale set"}
      *> control: set_locale_of_a_category_to_the_user_default
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.2.1: "The capability of setting the system default
      *> locale from COBOL is not provided." SYSTEM-DEFAULT is no first
      *> operand of SET LOCALE, which is a list of categories or
      *> USER-DEFAULT (§2023:14.9.39.2 Format 11, §2014:14.9.35.1 Format
      *> 11, §2002:14.8.35.1 Format 10).
      *> Fails if a compiler takes the statement as an extension without
      *> a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D821.
       PROCEDURE DIVISION.
       M.
<<         SET LOCALE SYSTEM-DEFAULT TO USER-DEFAULT.
           STOP RUN.
