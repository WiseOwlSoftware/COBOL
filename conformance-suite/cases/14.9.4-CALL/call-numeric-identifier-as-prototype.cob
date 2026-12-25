      *>--- conformance-case
      *> id: call-numeric-identifier-as-prototype
      *> rules: [2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1,
      *>    SR-14.9.4.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: call-numeric-identifier-as-prototype-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR1 (§2014:14.9.4.2 SR1, §2002:14.8.4.2 SR1),
      *> under the heading of every format: "Identifier-1 shall be
      *> defined as an alphanumeric, national, or program-pointer data
      *> item." W-NUM on the marked line is numeric and stands before
      *> AS and a program-prototype-name. The control names an
      *> alphanumeric item there. Fails if a compiler checks
      *> identifier-1 only in a CALL without AS, where no prototype
      *> says what is called.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NIAS IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM P3NIAS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NIA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P3NIAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NAME PIC X(8) VALUE "P3NIAS".
       01 W-NUM PIC 9(8) VALUE 12345678.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL W-NUM AS P3NIAS
           DISPLAY "RETURNED"
           STOP RUN.
       END PROGRAM P3NIA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NIAS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM P3NIAS.
