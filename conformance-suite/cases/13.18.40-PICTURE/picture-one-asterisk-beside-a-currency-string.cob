      *>--- conformance-case
      *> id: picture-one-asterisk-beside-a-currency-string
      *> rules: [2002-SR-13.16.38.2-24, 2014-SR-13.18.40.2-25,
      *>    SR-13.18.40.3-27]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture-one-asterisk-beside-a-currency-string-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR27 (§2014:13.18.40.2 SR25, §2002:13.16.38.2
      *> SR24): "No more than one of the following may be specified in
      *> character-string-1", and the list has "a string of two or more
      *> currency symbols" and "a string of one or more symbols '*'".
      *> The picture has two currency symbols and one asterisk. Fails
      *> if one asterisk is not counted as a string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310AS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E PIC $$*9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E.
           DISPLAY "[" E "]".
           STOP RUN.
