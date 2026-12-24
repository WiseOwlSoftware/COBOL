      *>--- conformance-case
      *> id: 2002-GR-8_2-p14
      *> rules: [2002-GR-8.2-p14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p14: "may include categories and cultural elements
      *> not used by COBOL". WiseOwl COBOL's choice: LC_ALL sets the
      *> categories COBOL uses, and what else a locale of the host
      *> holds has no effect on a statement. The row is ruled
      *> implementor-only (conformance-suite/implementor-only.json);
      *> this test pins the choice.
      * LC_ALL may hold more than COBOL uses; the form is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCALL.
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           DISPLAY "LC_ALL SET"
           STOP RUN.
