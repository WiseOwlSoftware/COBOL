      *>--- conformance-case
      *> id: repository-second-intrinsic-name-as-data-name
      *> rules: [SR-12.3.8.3-12, 2014-SR-12.3.7.2-12,
      *>    2002-SR-12.2.7.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: repository-second-intrinsic-name-as-data-name-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR12 (§2014:12.3.7.2 SR12, §2002:12.2.7.2 SR12):
      *> "Intrinsic-function-name-1 shall not be specified as a
      *> user-defined word within the scope of this REPOSITORY
      *> paragraph." The function-specifier lists MAX and MIN; MIN, the
      *> second name, is defined as a data-name. MIN is no reserved word
      *> of any edition, so only this rule forbids the entry.
      *> Fails if only the first name of the list is taken, or if a
      *> data-name is not checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RISNAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MAX MIN INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  MIN PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
