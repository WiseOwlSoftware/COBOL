      *>--- conformance-case
      *> id: multiply-giving-a-second-item-alphanumeric
      *> rules: [1985-SR-VI.6.20.3-1, 2002-SR-14.8.25.2-2,
      *>    2014-SR-14.9.25.2-2, SR-14.9.26.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: multiply-giving-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.20.3 SR1: "each identifier following the word GIVING
      *> must refer to either an elementary numeric item or an elementary
      *> numeric edited item." (§2002:14.8.25.2 SR2, §2014:14.9.25.2 SR2,
      *> §2023:14.9.26.3 SR2.) N is numeric, X, the second one, is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MULTIPLY 2 BY 3 GIVING N X.
           DISPLAY "DONE".
           STOP RUN.
