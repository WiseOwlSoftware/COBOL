      *>--- conformance-case
      *> id: g2-gu-ws-national-signed-not-separate
      *> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3,
      *>    2002-SR-13.16.27.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group_usage_national_signed_separate
      *> source-format: fixed
      *>---
      *> §2002:13.16.27.2 SR3 (GROUP-USAGE NATIONAL): "Any signed
      *> numeric data items shall be described with the SIGN IS
      *> SEPARATE clause." N is signed numeric under a national group
      *> with no SIGN clause at all. A prohibiting syntax rule: the
      *> program shall be refused (COBOL1653). Before kb/Work PB5711
      *> it compiled clean at 2002 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GUNSN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
<<         10 N PIC S9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
