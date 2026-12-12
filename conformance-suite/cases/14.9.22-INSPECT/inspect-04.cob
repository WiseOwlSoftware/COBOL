      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3233-inspect-figurative-literal4-size
      *> rules: [SR-14.9.22.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB3233 - ISO 14.9.22.3 SR9: literal-4 and literal-5
      *> "shall be the same size except when literal-5 is a figurative
      *> constant". SPACE as literal-4 is "an implicit one character
      *> data item" (SR3), and "QR" is two characters. It compiled
      *> clean and converted each space to Q.
      *> Expected: COBOL0846 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG3233C4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(6) VALUE "A B C ".
       PROCEDURE DIVISION.
           INSPECT Y CONVERTING SPACE TO "QR".
           DISPLAY Y.
           STOP RUN.
      *>--- test
      *> id: pb4305-inspect-converting-to-all-at-85
      *> rules: [SR-14.9.22.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_inspect_converting_to_all_2002. COBOL-85 did not
      *>   allow a figurative constant beginning with ALL as the
      *>   CONVERTING TO operand (2002 Annex F.2 item 75). Expected:
      *>   COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "ABCAB".
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT S CONVERTING "AB" TO ALL "Z"
           STOP RUN.
      *>--- test
      *> id: pb4305_inspect_converting_to_all_2002
      *> rules: [SR-14.9.22.3-9]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 14.9.22.3 SR9: literal-4 and literal-5 are
      *>   the same size "except when literal-5 is a figurative
      *>   constant", and SR3 bars ALL from literal-1 to literal-4 only
      *>   (2002 Annex F.2 item 75). Each A and each B of "ABCAB"
      *>   becomes Z. Expected: "ZZCZZ". It fails if TO ALL "Z" is
      *>   refused or converts only the first character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "ABCAB".
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT S CONVERTING "AB" TO ALL "Z"
           DISPLAY S
           GOBACK.
       END PROGRAM PB4305IC.
      *>--- test
      *> id: pb5103-inspect-converting-identifier-size-85
      *> rules: [SR-14.9.22.3-9]
      *>---
      *> kb/Work PB5103: refused at --std 85 only.
      *> §1985:VI.6.18.3 SR9: "The size of literal-5 or the data item
      *> referenced by identifier-7 must be equal to the size of
      *> literal-4 or the data item referenced by identifier-6". WS-F
      *> is two characters and WS-T1 one, so CONVERTING WS-F TO WS-T1
      *> breaks the rule at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG5103C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X  PIC X(6) VALUE "ABCDAB".
       01  WS-F  PIC XX VALUE "AB".
       01  WS-T1 PIC X VALUE "0".
       01  WS-T2 PIC XX VALUE "00".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-X CONVERTING WS-F TO WS-T1.
           DISPLAY WS-X.
           STOP RUN.
