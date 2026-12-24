      *>--- conformance-case
      *> id: suite23_code_set_every_item_both_ways
      *> rules: [GR-13.18.13.4-3, GR-13.18.13.4-6, 2002-GR-13.16.13.3-3,
      *>    2002-GR-13.16.13.3-6, 2014-GR-13.18.13.3-3,
      *>    2014-GR-13.18.13.3-6]
      *> accept: {from: 2002}
      *> requires: [A.1-184-ebcdic, A.3-27, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.4 GR3: with no SELECT WHEN clause "the specified
      *> alphabet is used for code-set conversion of all data items in
      *> each record". GR6: on output each native character is replaced
      *> by its associated coded character, on input each coded
      *> character by its native one. (§2014:13.18.13.3 and
      *> §2002:13.16.13.3 GR3 and GR6 are the same rules.)
      *> The code-name EBCDIC is the implementor's (§2023:12.3.7.3
      *> SR15). Its A is hexadecimal C1, B C2, 0 to 9 are F0 to F9, - is
      *> 60 and + is 4E, where the native set is ISO/IEC 646.
      *> F has two record descriptions: a text item and a number with a
      *> separate sign, and one elementary item. B reads the same file
      *> with no CODE-SET clause, so it shows what is on the medium:
      *>   AB-12   C1 C2 60 F1 F2
      *>   BA21+   C2 C1 F2 F1 4E
      *> F reads its own records back. Then a REWRITE replaces -12 by
      *> +34, and the medium is read once more: C1 C2 4E F3 F4.
      *> Fails if the clause is ignored, if one direction is not
      *> converted, or if an item after the first of a record, or the
      *> second record description, is left out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CSEV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23csev.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "s23csev.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS EBC.
       01  F-ONE.
           05  F-A PIC X(2).
           05  F-N PIC S99 SIGN IS LEADING SEPARATE CHARACTER.
       01  F-TWO PIC X(5).
       FD  B.
       01  B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-AS-EXPECTED PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AB" TO F-A.
           MOVE -12 TO F-N.
           WRITE F-ONE.
           MOVE "BA21+" TO F-TWO.
           WRITE F-TWO.
           CLOSE F.
           MOVE X"C1C260F1F2" TO W-AS-EXPECTED.
           PERFORM MEDIUM-P.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "READ BACK " F-ONE.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "READ BACK " F-TWO.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           MOVE +34 TO F-N.
           REWRITE F-ONE.
           CLOSE F.
           MOVE X"C1C24EF3F4" TO W-AS-EXPECTED.
           PERFORM MEDIUM-P.
           STOP RUN.
       MEDIUM-P.
           OPEN INPUT B.
           READ B AT END DISPLAY "NO RECORD" END-READ.
           PERFORM SHOW-P.
           READ B AT END DISPLAY "NO RECORD" END-READ.
           MOVE X"C2C1F2F14E" TO W-AS-EXPECTED.
           PERFORM SHOW-P.
           CLOSE B.
       SHOW-P.
           IF B-REC = W-AS-EXPECTED
               DISPLAY "MEDIUM CONVERTED"
           ELSE
               DISPLAY "MEDIUM NOT CONVERTED [" B-REC "]"
           END-IF.
