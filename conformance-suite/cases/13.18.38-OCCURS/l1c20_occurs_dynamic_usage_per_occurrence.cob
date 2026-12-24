      *>--- conformance-case
      *> id: l1c20_occurs_dynamic_usage_per_occurrence
      *> rules: [GR-13.18.38.4-1, 2014-GR-8.5.1-p1, 2014-DOC-A.3-17,
      *>    2014-GR-13.18.38.3-1, 2014-GR-13.18.60.3-10]
      *> accept: {from: 2014}
      *> requires: [A.3-15, A.3-23, A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.4 GR1 — the USAGE clause of an OCCURS DYNAMIC
      *> (format 4) entry applies to each occurrence: every element of
      *> the dynamic-capacity table has the clause's storage form.
      *>
      *> THE RULES.
      *> §2023:13.18.38.4 GR1 (FORMATS 1, 2 AND 4): "Except for the OCCURS
      *>   clause itself, all data description clauses associated
      *>   with an item whose description includes an OCCURS clause
      *>   apply to each occurrence of the item described."
      *>   OK  §2023:13.18.38.4 GR1  (General rules)
      *> §2023:8.5.1.9.2: a dynamic-capacity table element referenced as a
      *>   sending operand gives "the same [result] as for a
      *>   fixed-capacity table whose number of occurrences is the
      *>   current capacity of the table".
      *>   OK  §2023:8.5.1.9.2   (Operations on a single element)
      *> §2023:15.14.1: "The BYTE-LENGTH function returns an integer equal
      *>   to the length of the argument in bytes."
      *>   OK  §2023:15.14.1   (General)
      *> §2023:13.18.40.5 Table 8: '-' gives space for a positive or zero
      *>   value, '-' for a negative value.
      *> The storage one occurrence takes is the implementor's
      *>   determination, docs/CONFORMANCE.md DOC-A.1-205 (BINARY:
      *>   3-4 digits is 2 bytes), DOC-A.1-215 (PACKED-DECIMAL:
      *>   digits/2 + 1 bytes, so 3 digits is 2) and DOC-A.1-209
      *>   (DISPLAY: one byte per character position).
      *> The companion golden l1c20_occurs_usage_per_occurrence pins
      *> formats 1 and 2.
      *>
      *> DERIVATION (FROM 3: current capacity 3, every occurrence set
      *> before it is read; the length is asked of occurrences 1-3).
      *> PL=2 2 2  PACKED-DECIMAL S9(3): 2 bytes each.
      *> BL=2 2 2  BINARY S9(4): 2 bytes each.
      *> DL=3 3 3  DISPLAY 9(3): 3 bytes each.
      *> P3 = -9 + (-5) = -14; P2 = 7; B3 = -1 - (-300) = 299;
      *> D = [001][002][003]. A wrong implementation that gave only
      *> the first element the clause would change a later length or
      *> value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 P  PIC S9(3) PACKED-DECIMAL OCCURS DYNAMIC FROM 3 TO 9.
       01 G2.
          05 B  PIC S9(4) BINARY OCCURS DYNAMIC FROM 3 TO 9.
       01 G3.
          05 D  PIC 9(3) OCCURS DYNAMIC FROM 3 TO 9.
       01 E     PIC -999.
       01  FN-BYTE-LENGTH-E1 PIC X.
       01  FN-BYTE-LENGTH-E2 PIC X.
       01  FN-BYTE-LENGTH-E3 PIC X.
       01  FN-BYTE-LENGTH-E4 PIC X.
       01  FN-BYTE-LENGTH-E5 PIC X.
       01  FN-BYTE-LENGTH-E6 PIC X.
       01  D-E1 PIC ZZ9.
       01  D-E2 PIC ZZ9.
       01  D-E3 PIC ZZ9.
       01  FN-BYTE-LENGTH-E7 PIC X.
       01  FN-BYTE-LENGTH-E8 PIC X.
       01  FN-BYTE-LENGTH-E9 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -5 TO P (1).
           MOVE 7 TO P (2).
           MOVE -9 TO P (3).
           ADD P (1) TO P (3).
           MOVE P (3) TO E.
           DISPLAY "P3=[" E "]".
           MOVE P (2) TO E.
           DISPLAY "P2=[" E "]".
           MOVE FUNCTION BYTE-LENGTH (P (1)) TO FN-BYTE-LENGTH-E1
           MOVE FUNCTION BYTE-LENGTH (P (2)) TO FN-BYTE-LENGTH-E2
           MOVE FUNCTION BYTE-LENGTH (P (3)) TO FN-BYTE-LENGTH-E3
           DISPLAY "PL=" FN-BYTE-LENGTH-E1
              " " FN-BYTE-LENGTH-E2
              " " FN-BYTE-LENGTH-E3.
           MOVE -300 TO B (1).
           MOVE 1234 TO B (2).
           MOVE -1 TO B (3).
           SUBTRACT B (1) FROM B (3).
           MOVE B (3) TO E.
           DISPLAY "B3=[" E "]".
           MOVE FUNCTION BYTE-LENGTH (B (1)) TO FN-BYTE-LENGTH-E4
           MOVE FUNCTION BYTE-LENGTH (B (2)) TO FN-BYTE-LENGTH-E5
           MOVE FUNCTION BYTE-LENGTH (B (3)) TO FN-BYTE-LENGTH-E6
           DISPLAY "BL=" FN-BYTE-LENGTH-E4
              " " FN-BYTE-LENGTH-E5
              " " FN-BYTE-LENGTH-E6.
           MOVE 1 TO D (1).
           MOVE 2 TO D (2).
           MOVE 3 TO D (3).
           MOVE D (1) TO D-E1
           MOVE D (2) TO D-E2
           MOVE D (3) TO D-E3
           DISPLAY "D=[" D-E1 "][" D-E2 "][" D-E3 "]".
           MOVE FUNCTION BYTE-LENGTH (D (1)) TO FN-BYTE-LENGTH-E7
           MOVE FUNCTION BYTE-LENGTH (D (2)) TO FN-BYTE-LENGTH-E8
           MOVE FUNCTION BYTE-LENGTH (D (3)) TO FN-BYTE-LENGTH-E9
           DISPLAY "DL=" FN-BYTE-LENGTH-E7
              " " FN-BYTE-LENGTH-E8
              " " FN-BYTE-LENGTH-E9.
           STOP RUN.
