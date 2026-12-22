      *>--- conformance-case
      *> id: GR-8_2_1-p9
      *> rules: [GR-8.2.1-p9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.2.1. The system default locale cannot be set. A
      *> refusal: WiseOwl refuses the program at 2023 with COBOL0901; a
      *> compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D821.
       PROCEDURE DIVISION.
       M.
           SET LOCALE SYSTEM-DEFAULT TO USER-DEFAULT.
           STOP RUN.
