      *>--- conformance-case
      *> id: suite02_code_set_of_a_from_operand
      *> rules: [2002-GR-13.16.13.3-4, 2014-GR-13.18.13.3-4,
      *>    GR-13.18.13.4-4]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.4 GR4 (§2014:13.18.13.3 GR4 and
      *> §2002:13.16.13.3 GR4 the same): "If there are no record
      *> description entries associated with the file, the record
      *> description used for conversion is the description of the
      *> identifier or literal specified in the FROM phrase of a WRITE
      *> or REWRITE statement specifying the FILE option."
      *> N has no record description. BN, which has no CODE-SET clause,
      *> shows the medium: under OTHER-SET, in which neither A nor B
      *> has its native code, ABBABA is written as six characters that
      *> are not ABBABA, equal where its own are equal. The first
      *> record comes from the literal of WRITE; the second is replaced
      *> by the item of REWRITE, BAABAB, and is converted the same way.
      *> Fails if the literal, or the operand of REWRITE, is not
      *> converted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ACSF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT N ASSIGN TO "r7acsf.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT BN ASSIGN TO "r7acsf.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  N RECORD CONTAINS 6 CHARACTERS
           CODE-SET IS OTHER-SET.
       FD  BN.
       01  BN-TEXT.
           05  BN-C PIC X OCCURS 6.
       WORKING-STORAGE SECTION.
       01  W-REC PIC X(6) VALUE "BAABAB".
       01  W-X PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT N
           WRITE FILE N FROM "ABBABA"
           WRITE FILE N FROM "BBBBBB"
           CLOSE N
           OPEN I-O N
           READ N INTO W-X AT END DISPLAY "NO RECORD" END-READ
           READ N INTO W-X AT END DISPLAY "NO RECORD" END-READ
           REWRITE FILE N FROM W-REC
           CLOSE N
           OPEN INPUT BN
           READ BN AT END DISPLAY "NO RECORD" END-READ
           IF BN-C (1) NOT = "A" AND BN-C (2) NOT = "B"
               AND BN-C (1) NOT = BN-C (2)
               AND BN-C (1) = BN-C (4) AND BN-C (4) = BN-C (6)
               AND BN-C (2) = BN-C (3) AND BN-C (3) = BN-C (5)
               DISPLAY "LITERAL CONVERTED"
           ELSE DISPLAY "LITERAL NOT CONVERTED" END-IF
           READ BN AT END DISPLAY "NO RECORD" END-READ
           IF BN-C (1) NOT = "B" AND BN-C (2) NOT = "A"
               AND BN-C (1) NOT = BN-C (2)
               AND BN-C (1) = BN-C (4) AND BN-C (4) = BN-C (6)
               AND BN-C (2) = BN-C (3) AND BN-C (3) = BN-C (5)
               DISPLAY "REWRITE CONVERTED"
           ELSE DISPLAY "REWRITE NOT CONVERTED" END-IF
           CLOSE BN
           STOP RUN.
