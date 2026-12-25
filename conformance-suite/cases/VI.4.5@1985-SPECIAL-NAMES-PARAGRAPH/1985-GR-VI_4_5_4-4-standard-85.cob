      *>--- conformance-case
      *> id: 1985-GR-VI_4_5_4-4-standard-85
      *> rules: [1985-GR-VI.4.5.4-4, 1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR4: "When alphabet-name-1 is referenced in the
      *> SYMBOLIC CHARACTERS clause or in a CODE-SET clause in a file
      *> description entry (see page VII-24, The CODE-SET Clause), the
      *> ALPHABET clause specifies a character code set." GR4a:
      *> STANDARD-1 is the code of American National Standard X3.4-1977,
      *> STANDARD-2 the International Reference Version of the ISO 7-bit
      *> code. GR8: with the IN phrase integer-1 is the ordinal position
      *> in that character set.
      *> Derivation: in both codes the digits 0 to 9 have the values 48
      *> to 57 and the letters A to Z the values 65 to 90, so the
      *> ordinal positions, which begin with 1, are 49 to 58 and 66 to
      *> 91: positions 66, 91, 49 and 58 are A, Z, 0 and 9, and 98 is
      *> the letter a.
      *> As the program collating sequence STANDARD-2 puts 9 before A
      *> and A before a.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4STD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-CODE.
       SPECIAL-NAMES.
           ALPHABET ANSI-CODE IS STANDARD-1
           ALPHABET ISO-CODE IS STANDARD-2
           SYMBOLIC CHARACTERS N1 N2 N3 N4 N5
               ARE 66 91 49 58 98 IN ANSI-CODE
           SYMBOLIC CHARACTERS I1 I2 I3 I4 I5
               ARE 66 91 49 58 98 IN ISO-CODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHOWN.
           05  C1 PIC X.
           05  C2 PIC X.
           05  C3 PIC X.
           05  C4 PIC X.
           05  C5 PIC X.
       01  NINE   PIC X VALUE "9".
       01  BIG-A  PIC X VALUE "A".
       01  SMALL  PIC X VALUE "a".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N1 TO C1.
           MOVE N2 TO C2.
           MOVE N3 TO C3.
           MOVE N4 TO C4.
           MOVE N5 TO C5.
           DISPLAY "STANDARD-1 " SHOWN.
           MOVE I5 TO C1.
           MOVE I4 TO C2.
           MOVE I3 TO C3.
           MOVE I2 TO C4.
           MOVE I1 TO C5.
           DISPLAY "STANDARD-2 " SHOWN.
           IF NINE < BIG-A
               DISPLAY "9 BEFORE A"
           ELSE
               DISPLAY "A BEFORE 9".
           IF BIG-A < SMALL
               DISPLAY "A BEFORE SMALL A"
           ELSE
               DISPLAY "SMALL A BEFORE A".
           STOP RUN.
