      *>--- conformance-case
      *> id: GR-8_5_1_1-p2-hexadecimal
      *> rules: [GR-8.5.1.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.1 p2: "The hexadecimal literal formats specify the
      *> bit patterns to be used at runtime." §2023:15.19.3 AR7: with
      *> the source-format ANY the contents need not be valid
      *> characters; §2023:15.19.4 RV2: with ANUM HEX the value is "a
      *> string of hexadecimal digits in display format that represent
      *> the value expressed in argument-1".
      *> Derivation: the digits that come back are the digits of the
      *> literals, whatever characters they are. A compiler that
      *> converts the literal from its own coded character set to the
      *> one of the runtime, as the other formats are converted, changes
      *> them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXBITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE X"C15A" TO A
           IF FUNCTION CONVERT (A ANY ANUM HEX) = "C15A"
               DISPLAY "C15A KEPT"
           ELSE DISPLAY "C15A CHANGED" END-IF
           MOVE X"5AA3" TO A
           IF FUNCTION CONVERT (A ANY ANUM HEX) = "5AA3"
               DISPLAY "5AA3 KEPT"
           ELSE DISPLAY "5AA3 CHANGED" END-IF
           STOP RUN.
