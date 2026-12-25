      *>--- conformance-case
      *> id: set-false-second-condition-name-without-the-phrase
      *> rules: [SR-14.9.39.3-7, 2014-SR-14.9.35.2-7,
      *>    2002-SR-14.8.35.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-false-second-condition-name-without-the-phrase-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR7 (§2014:14.9.35.2 SR7, §2002:14.8.35.2
      *> SR7): "If the FALSE phrase is specified, the FALSE phrase
      *> shall be specified in the VALUE clause of the data description
      *> entry for condition-name-1." C1 of the marked statement has
      *> the phrase, and C2, the second condition-name of the list, has
      *> not. Fails if only the first one is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETF2ND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V1 PIC 9 VALUE 1.
          88 C1 VALUE 1 WHEN SET TO FALSE 0.
       01 V2 PIC 9 VALUE 1.
          88 C2 VALUE 1.
          88 D2 VALUE 1 WHEN SET TO FALSE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET C1 C2 TO FALSE
           IF V1 = 0 AND V2 = 0 DISPLAY "ZERO" END-IF
           STOP RUN.
