      *>--- conformance-case
      *> id: national-group-value-alphanumeric-literal
      *> rules: [SR-13.18.63.3-13, 2014-SR-13.18.63.2-12,
      *>    2002-SR-13.16.61.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    national-group-value-alphanumeric-literal-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR13 (§2014:13.18.63.2 SR12, §2002:13.16.61.2
      *> SR11): "If the VALUE clause is specified at the group level,
      *> literal-1 shall be of the same category as the group item". G
      *> is a national group item, of category national, and the
      *> literal is alphanumeric. Fails if every group item is taken as
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGVALA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 G GROUP-USAGE NATIONAL VALUE "ABCD".
          05 X PIC N(2).
          05 Y PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           IF Y = N"CD"
               DISPLAY "Y IS CD"
           ELSE
               DISPLAY "Y IS WRONG"
           END-IF
           STOP RUN.
