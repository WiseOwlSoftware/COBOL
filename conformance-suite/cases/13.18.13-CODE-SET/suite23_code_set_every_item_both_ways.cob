      *>--- conformance-case
      *> id: suite23_code_set_every_item_both_ways
      *> rules: [GR-13.18.13.4-3, GR-13.18.13.4-6, 2002-GR-13.16.13.3-3,
      *>    2002-GR-13.16.13.3-6, 2014-GR-13.18.13.3-3,
      *>    2014-GR-13.18.13.3-6]
      *> accept: {from: 2002}
      *> requires: [A.1-184, A.3-27, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.4 GR3: with no SELECT WHEN clause "the specified
      *> alphabet is used for code-set conversion of all data items in
      *> each record". GR6: on output each native character is replaced
      *> by its associated coded character, on input each coded
      *> character by its native one. (§2014:13.18.13.3 and
      *> §2002:13.16.13.3 GR3 and GR6 are the same rules.)
      *> The alphabet is the code-name EBCDIC (§2023:12.3.7.3 SR15, a
      *> name of the implementor's), where the native set is ISO/IEC
      *> 646: in EBCDIC A is hexadecimal C1, B C2, 0 to 9 are F0 to F9,
      *> - is 60 and + 4E. FUNCTION ORD is one more than the code:
      *> 194, 195, 241 to 250, 97 and 79.
      *> F has two record descriptions: a text item and a number with a
      *> separate sign, and one elementary item. B reads the same file
      *> with no CODE-SET clause, so it shows what is on the medium:
      *>   AB-12   194 195  97 242 243
      *>   BA21+   195 194 243 242  79
      *> F reads its own records back. Then a REWRITE replaces -12 by
      *> +34, and the medium is shown once more: 79 244 245.
      *> Fails if the clause is ignored, if one direction is not
      *> converted, or if an item after the first of a record, or the
      *> second record description, is left out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CSEV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET SW IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23csev.dat" ORGANIZATION SEQUENTIAL.
           SELECT B ASSIGN TO "s23csev.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS SW.
       01  F-ONE.
           05  F-A PIC X(2).
           05  F-N PIC S99 SIGN IS LEADING SEPARATE CHARACTER.
       01  F-TWO PIC X(5).
       FD  B.
       01  B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  I PIC 9.
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AB" TO F-A. MOVE -12 TO F-N.
           WRITE F-ONE.
           MOVE "BA21+" TO F-TWO.
           WRITE F-TWO.
           CLOSE F.
           PERFORM MEDIUM-P.
           PERFORM BACK-P.
           OPEN I-O F.
           READ F AT END DISPLAY "END" END-READ.
           MOVE +34 TO F-N.
           REWRITE F-ONE.
           CLOSE F.
           PERFORM MEDIUM-P.
           STOP RUN.
       MEDIUM-P.
           OPEN INPUT B.
           PERFORM 2 TIMES
               READ B AT END DISPLAY "END" END-READ
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
                   COMPUTE E = FUNCTION ORD (B-REC (I:1))
                   DISPLAY E WITH NO ADVANCING
               END-PERFORM
               DISPLAY " "
           END-PERFORM.
           CLOSE B.
       BACK-P.
           OPEN INPUT F.
           READ F AT END DISPLAY "END" END-READ.
           IF F-A = "AB" AND F-N = -12 DISPLAY "ONE BACK".
           READ F AT END DISPLAY "END" END-READ.
           IF F-TWO = "BA21+" DISPLAY "TWO BACK".
           CLOSE F.
