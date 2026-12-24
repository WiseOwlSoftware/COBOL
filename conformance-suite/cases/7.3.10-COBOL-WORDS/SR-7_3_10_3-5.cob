      *>--- conformance-case
      *> id: SR-7_3_10_3-5
      *> rules: [SR-7.3.10.3-5]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.10.3 SR5 (COBOL-WORDS directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.10.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>COBOL-WORDS UNDEFINE "VALIDATE"
       >>COBOL-WORDS UNDEFINE "TYPEDEF"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWORDS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VALIDATE PIC X(3) VALUE "ABC".
       01 TYPEDEF PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
           DISPLAY VALIDATE
           MOVE "XYZ" TO VALIDATE
           DISPLAY VALIDATE
           DISPLAY TYPEDEF
           STOP RUN.
       END PROGRAM CWORDS1.
