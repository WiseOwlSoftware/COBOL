      *>--- conformance-case
      *> id: SR-7_2_1-p2-falsepath-call-convention
      *> rules: [SR-7.2.1-p2]
      *> source-format: fixed
      *>---
      *> §2023:7.2.1: compiler directives shall be syntactically
      *> correct in the initial source text. BOGUS is neither COBOL
      *> nor a call-convention-name (§2023:7.3.9.2, §2023:8.3.2.3.2).
      *> The names are the implementor's: a WiseOwl case (COBOL1911),
      *> not a portable one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCF.
       PROCEDURE DIVISION.
       >>IF 1 = 2
       >>CALL-CONVENTION BOGUS
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
