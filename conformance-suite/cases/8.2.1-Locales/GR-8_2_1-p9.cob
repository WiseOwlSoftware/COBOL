      *>--- conformance-case
      *> id: GR-8_2_1-p9
      *> rules: [GR-8.2.1-p9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.2.1. The system default locale cannot be set. A
      *> refusal: SYSTEM-DEFAULT is no first operand of SET LOCALE, which
      *> is a list of categories or USER-DEFAULT (§2023:14.9.39.2 Format
      *> 11, §2014:14.9.35.1 Format 11, §2002:14.8.35.1 Format 10), so
      *> WiseOwl refuses the program with COBOL1666; a compiler that
      *> accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D821.
       PROCEDURE DIVISION.
       M.
           SET LOCALE SYSTEM-DEFAULT TO USER-DEFAULT.
           STOP RUN.
