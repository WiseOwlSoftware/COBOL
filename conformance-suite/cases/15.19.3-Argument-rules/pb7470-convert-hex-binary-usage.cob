      *>--- conformance-case
      *> id: pb7470-convert-hex-binary-usage
      *> rules: [AR-15.19.3-4]
      *> flag: {kind: syntax, at: {from: 2023},
      *>    why: "SR8 of the function-identifier sends to it"}
      *> control: pb7470-convert-hex-binary-usage-control
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:15.19.3 AR4: "When the source-format is HEX, argument-1
      *> shall be a valid string of hexadecimal digits of display or
      *> national usage representing complete bytes." B is of usage
      *> BINARY; the digits of its value, 4142, are hexadecimal digits
      *> of two complete bytes, so the usage alone breaks the rule.
      *> Fails if the digits of the value are taken as the string.
      *> (kb/Work PB7470)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7470CVB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(4) USAGE BINARY VALUE 4142.
       01 T PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION CONVERT(B HEX ANUM) TO T
           IF T = X"4142" DISPLAY "THE TWO BYTES"
           ELSE DISPLAY "OTHER BYTES" END-IF
           STOP RUN.
