      *>--- conformance-case
      *> id: 2014-SR-6_2_2_1-3
      *> rules: [2014-SR-6.2.2.1-3, 2014-SR-6.3.4-p7, 2002-SR-6.1.2.1-3,
      *>    2002-SR-6.2.4-p7, SR-6.2.3.2-3, SR-6.3.5-p6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: directive-indicator-on-one-line-control
      *> source-format: fixed
      *>---
      *> §2014:6.2.2.1 SR3 (§2002:6.1.2.1 SR3, §2023:6.2.3.2 SR3): "All
      *> the characters forming a multiple-character floating indicator
      *> shall be specified on the same line." The second character of
      *> the compiler directive indicator stands on the marked line,
      *> which the hyphen joins to the line before it. Joined, the two
      *> lines are a PAGE directive.
      *> Fails if the two lines are taken for the directive, or dropped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLDIR.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A".
           >
<<    -    >PAGE
           DISPLAY "B".
           STOP RUN.
