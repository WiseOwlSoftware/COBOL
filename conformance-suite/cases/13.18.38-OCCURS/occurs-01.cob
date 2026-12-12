      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4160-clause-diagnostics-name-the-phrase
      *> rules: [FMT-13.18.38.2, SR-13.18.38.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB4160, the DATA DIVISION half. A diagnostic about
      *> a clause names the clause as written: OCCURS ASCENDING KEY
      *> IS 'X' (13.18.38.2 prints ASCENDING or DESCENDING before
      *> KEY), OCCURS DEPENDING ON 'D', CODE-SET AL1 (13.18.13) and
      *> COLLATING SEQUENCE OF IK IS 'X' (12.4.5.7), never the
      *> clause's first word and an ellipsis, which the console
      *> renders as "OCCURS . KEY IS". SR3 of 13.18.38.3 requires
      *> the first KEY data-name to name the entry or a subordinate
      *> of it and every later one a subordinate. The conformance
      *> suite's refusal test checks the RENDERED text of every
      *> diagnostic for the elided opening.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4160D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 FOR NATIONAL IS UTF-8.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CSF ASSIGN TO "csf" ORGANIZATION IS SEQUENTIAL.
           SELECT IXF ASSIGN TO "ixf" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS IK
               COLLATING SEQUENCE OF IK IS NOSUCH.
       DATA DIVISION.
       FILE SECTION.
       FD CSF CODE-SET IS AL1.
       01 CSR PIC X(4).
       FD IXF.
       01 IXR.
          05 IK PIC X(4).
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(2).
       01 T1.
          05 E1 PIC X OCCURS 3 TIMES ASCENDING KEY IS NOSUCH1.
       01 T2.
          05 E2 PIC X OCCURS 1 TO 5 TIMES DEPENDING ON NOSUCH2.
       01 T3.
          05 E3 PIC X OCCURS 3 TIMES DESCENDING KEY IS E3 E3.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb4435-occurs-bound-data-name-at-85
      *> rules: [FMT-13.18.38.2, SR-5.5-1, SR-13.10.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4435 - OCCURS K TIMES with K a data-name. integer-2
      *>   is "a fixed-point integer literal" (ISO 5.5 1)); the word
      *>   13.10.3 SR2 lets stand there is a constant-name, which COBOL-85
      *>   does not have. So at 85 the refusal (COBOL1547) says K is not
      *>   an integer literal and offers no constant-name. It fails if the
      *>   85 refusal names a constant-name as what the position admits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4435C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 T.
          05 E PIC X OCCURS K TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
      *>--- test
      *> id: pb4435-occurs-bound-omitted-at-85
      *> rules: [FMT-13.18.38.2, SR-5.5-1, SR-13.10.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4435 - OCCURS 0 TO TIMES omits integer-2. At COBOL-85
      *>   the position takes an integer literal only: ISO 5.5 1) makes
      *>   integer-n "a fixed-point integer literal", and the word 13.10.3
      *>   SR2 lets stand there ("constant-name-1 may be used anywhere that
      *>   a format specifies a literal") is a constant-name, which the
      *>   COBOL-2002 constant entry introduced. So the refusal expects an
      *>   integer literal and names no user-defined word. It fails if the
      *>   sentence offers 'a user-defined word' at 85. Its twin
      *>   pb4301-occurs-to-without-integer-2 names the word from 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4435A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 T.
          05 E PIC X OCCURS 0 TO TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
      *>--- test
      *> id: l1c20_occurs_dynamic_clauses_per_occurrence
      *> rules: [GR-13.18.38.4-1]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.4 GR1 — every data description clause of an
      *> OCCURS DYNAMIC (format 4) entry applies to each occurrence.
      *>
      *> THE RULES.
      *> §2023:13.18.38.4 GR1 (FORMATS 1, 2 AND 4): "Except for the OCCURS
      *>   clause itself, all data description clauses associated
      *>   with an item whose description includes an OCCURS clause
      *>   apply to each occurrence of the item described."
      *>   OK  §2023:13.18.38.4 GR1  (General rules)
      *> §2023:8.5.1.9.2: a receiving reference within the current capacity
      *>   behaves "the same as for a fixed-capacity table whose
      *>   number of occurrences is the current capacity".
      *>   OK  §2023:8.5.1.9.2   (Operations on a single element)
      *> The per-clause results applied to EACH occurrence:
      *> §2023:13.18.40.5 GR5 + Table 8: '-' gives space for a positive or
      *>   zero value, '-' for a negative value.
      *>   OK  §2023:13.18.40.5 GR5  (Editing rules)
      *> §2023:13.18.32.4 GR2: JUSTIFIED data "is aligned at the rightmost
      *>   character position ... with ... space fill for the
      *>   leftmost character positions."
      *>   OK  §2023:13.18.32.4 GR2  (General rules)
      *> §2023:13.18.8.4 GR1: BLANK WHEN ZERO "the content of the data item
      *>   is set to all spaces when the item is a receiving operand
      *>   and the value being stored is zero."
      *>   OK  §2023:13.18.8.4 GR1  (General rules)
      *> §2023:13.18.52.4 GR6b SIGN ... SEPARATE: "The operational signs
      *>   for positive and negative are the basic special
      *>   characters '+' and '-', respectively."
      *>   OK  §2023:13.18.52.4 GR6b  (General rules)
      *> The companion 85 golden l1c20_occurs_clauses_per_occurrence
      *> pins formats 1 and 2.
      *>
      *> DERIVATION (FROM 3: current capacity 3, every occurrence set
      *> before it is displayed).
      *> E=[-005][ 007][-005]  PIC -9(3): -5, 7, -5.
      *> J=[   A][  BC][ DEF]  JUSTIFIED RIGHT X(4): "A", "BC", "DEF".
      *> B=[   ][012][   ]     BLANK WHEN ZERO 9(3): 0, 12, 0.
      *> S=[+000][-004][+025]  SIGN LEADING SEPARATE S9(3): 0, -4, 25.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 E  PIC -9(3) OCCURS DYNAMIC FROM 3 TO 9.
       01 G2.
          05 J  PIC X(4) JUSTIFIED RIGHT OCCURS DYNAMIC FROM 3 TO 9.
       01 G3.
          05 B  PIC 9(3) BLANK WHEN ZERO OCCURS DYNAMIC FROM 3 TO 9.
       01 G4.
          05 S  PIC S9(3) SIGN LEADING SEPARATE
                OCCURS DYNAMIC FROM 3 TO 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -5 TO E (1).
           MOVE 7 TO E (2).
           MOVE -5 TO E (3).
           DISPLAY "E=[" E (1) "][" E (2) "][" E (3) "]".
           MOVE "A" TO J (1).
           MOVE "BC" TO J (2).
           MOVE "DEF" TO J (3).
           DISPLAY "J=[" J (1) "][" J (2) "][" J (3) "]".
           MOVE 0 TO B (1).
           MOVE 12 TO B (2).
           MOVE 0 TO B (3).
           DISPLAY "B=[" B (1) "][" B (2) "][" B (3) "]".
           MOVE 0 TO S (1).
           MOVE -4 TO S (2).
           MOVE 25 TO S (3).
           DISPLAY "S=[" S (1) "][" S (2) "][" S (3) "]".
           GOBACK.
       END PROGRAM L1C20H.
      *>--- test
      *> id: l1c20_occurs_dynamic_usage_per_occurrence
      *> rules: [GR-13.18.38.4-1]
      *> accept: [2014, 2023]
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
           DISPLAY "PL=" FUNCTION BYTE-LENGTH(P (1))
              " " FUNCTION BYTE-LENGTH(P (2))
              " " FUNCTION BYTE-LENGTH(P (3)).
           MOVE -300 TO B (1).
           MOVE 1234 TO B (2).
           MOVE -1 TO B (3).
           SUBTRACT B (1) FROM B (3).
           MOVE B (3) TO E.
           DISPLAY "B3=[" E "]".
           DISPLAY "BL=" FUNCTION BYTE-LENGTH(B (1))
              " " FUNCTION BYTE-LENGTH(B (2))
              " " FUNCTION BYTE-LENGTH(B (3)).
           MOVE 1 TO D (1).
           MOVE 2 TO D (2).
           MOVE 3 TO D (3).
           DISPLAY "D=[" D (1) "][" D (2) "][" D (3) "]".
           DISPLAY "DL=" FUNCTION BYTE-LENGTH(D (1))
              " " FUNCTION BYTE-LENGTH(D (2))
              " " FUNCTION BYTE-LENGTH(D (3)).
           GOBACK.
       END PROGRAM L1C20V.
      *>--- test
      *> id: l1c20_occurs_usage_per_occurrence
      *> rules: [GR-13.18.38.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.4 GR1 — the USAGE clause of an OCCURS entry
      *> applies to each occurrence (formats 1 and 2): the storage form
      *> is the clause's, on the LAST occurrence as on the first.
      *>
      *> THE RULES.
      *> §2023:13.18.38.4 GR1: "Except for the OCCURS clause itself, all
      *>   data description clauses associated with an item whose
      *>   description includes an OCCURS clause apply to each
      *>   occurrence of the item described."
      *>   OK  §2023:13.18.38.4 GR1  (General rules)
      *> §2023:13.18.38.4 GR7: "The value of the data item referenced by
      *>   data-name-1 represents the current number of occurrences of
      *>   the subject of the entry."
      *>   OK  §2023:13.18.38.4 GR7  (General rules)
      *> §2023:13.18.38.4 GR8a: when data-name-1 is outside the
      *>   occurs-depending group, only that part of the table area
      *>   specified by its value at the start of the operation is
      *>   used (the printed text of GR8 a), read from the spec).
      *> §2023:14.9.25.4 GR4: "Any move that is not an elementary move, and
      *>   does not reference a variable-length group, is treated
      *>   exactly as if it were an alphanumeric to alphanumeric
      *>   elementary move"
      *>   OK  §2023:14.9.25.4 GR4  (General rules)
      *> §2023:14.6.8.5: alphanumeric receiving data is "aligned at the
      *>   leftmost character position in the data item with space fill
      *>   or truncation to the right".
      *>   OK  §2023:14.6.8.5   (Receiving data items of categories ...)
      *> §2023:13.18.40.5 Table 8: '-' gives space for a positive or zero
      *>   value, '-' for a negative value.
      *> The storage the clause gives one occurrence is the
      *>   implementor's determination, docs/CONFORMANCE.md DOC-A.1-205
      *>   (BINARY: 3-4 digits is 2 bytes), DOC-A.1-215 (PACKED-DECIMAL:
      *>   digits/2 + 1 bytes, so 3 digits is 2) and DOC-A.1-209
      *>   (DISPLAY: one byte per character position).
      *>
      *> DERIVATION. Each group is moved to X PIC X(9) (preset to all
      *> nines): the group's bytes are copied and the rest of X is
      *> space filled. X(7:3) is therefore the part of X beyond the
      *> group's third occurrence, so it answers the group's size.
      *> G1 PACKED-DECIMAL 3 x 2 = 6 bytes: X(7:3) = spaces. A wrong
      *>   implementation that stored the later occurrences in DISPLAY
      *>   form would make the group 9 bytes and X(7:3) digits.
      *> G2 BINARY 3 x 2 = 6 bytes: X(7:3) = spaces.
      *> G3 DISPLAY control, 3 x 3 = 9 bytes holding 001 002 003:
      *>   X(7:3) = "003".
      *> G4 format 2, N = 3 (GR8 a): 3 x 2 = 6 bytes: X(7:3) = spaces.
      *> The arithmetic runs on the LAST occurrence, reading the first:
      *> P3 = -9 + (-5) = -14; B3 = -1 - (-300) = 299;
      *> Q3 = (-3) * 8 = -24; P2 = 7 stays 7. Each is shown through
      *> E PIC -999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 P  PIC S9(3) PACKED-DECIMAL OCCURS 3 TIMES.
       01 G2.
          05 B  PIC S9(4) BINARY OCCURS 3 TIMES.
       01 G3.
          05 D  PIC 9(3) OCCURS 3 TIMES.
       01 N     PIC 9 VALUE 3.
       01 G4.
          05 Q  PIC S9(3) PACKED-DECIMAL
                OCCURS 1 TO 4 TIMES DEPENDING ON N.
       01 X     PIC X(9).
       01 E     PIC -999.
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
           MOVE ALL "9" TO X.
           MOVE G1 TO X.
           DISPLAY "G1=[" X (7:3) "]".
           MOVE -300 TO B (1).
           MOVE 1234 TO B (2).
           MOVE -1 TO B (3).
           SUBTRACT B (1) FROM B (3).
           MOVE B (3) TO E.
           DISPLAY "B3=[" E "]".
           MOVE ALL "9" TO X.
           MOVE G2 TO X.
           DISPLAY "G2=[" X (7:3) "]".
           MOVE 1 TO D (1).
           MOVE 2 TO D (2).
           MOVE 3 TO D (3).
           MOVE ALL "9" TO X.
           MOVE G3 TO X.
           DISPLAY "G3=[" X (7:3) "]".
           MOVE 8 TO Q (1).
           MOVE 6 TO Q (2).
           MOVE -3 TO Q (3).
           MULTIPLY Q (1) BY Q (3).
           MOVE Q (3) TO E.
           DISPLAY "Q3=[" E "]".
           MOVE ALL "9" TO X.
           MOVE G4 TO X.
           DISPLAY "G4=[" X (7:3) "]".
           EXIT PROGRAM.
       END PROGRAM L1C20U.
      *>--- test
      *> id: l1c20_occurs_clauses_per_occurrence
      *> rules: [GR-13.18.38.4-1, GR-13.18.38.4-4, 1985-GR-VI.5.8.4-1]
      *> accept: [85]
      *>---
      *> ISO §2023:13.18.38.4 GR1, GR4 — every data description clause of an
      *> OCCURS entry applies to each occurrence (formats 1 and 2); a
      *> format 1 table has exactly integer-2 occurrences.
      *>
      *> THE RULES.
      *> §2023:13.18.38.4 GR1: "Except for the OCCURS clause itself, all
      *>   data description clauses associated with an item whose
      *>   description includes an OCCURS clause apply to each
      *>   occurrence of the item described."
      *>   OK  §2023:13.18.38.4 GR1  (General rules)
      *> §2023:13.18.38.4 GR4: "The value of integer-2 represents the fixed
      *>   number of occurrences of the subject of the entry."
      *>   OK  §2023:13.18.38.4 GR4  (General rules)
      *> §2023:13.18.38.4 GR7: "The value of the data item referenced by
      *>   data-name-1 represents the current number of occurrences
      *>   of the subject of the entry."
      *>   OK  §2023:13.18.38.4 GR7  (General rules)
      *> The per-clause results the derivation applies to EACH
      *> occurrence:
      *> §2023:13.18.40.5 GR5 "Fixed insertion editing results in the
      *>   insertion character(s) occupying the same character
      *>   position(s) in the edited item as the associated symbol
      *>   occupies in character-string-1." Table 8: '-' gives space
      *>   for a positive or zero value, '-' for a negative value.
      *>   OK  §2023:13.18.40.5 GR5  (Editing rules)
      *> §2023:13.18.40.5 GR7 "If the symbol 'Z' is used, the replacement
      *>   character is the character space"
      *>   OK  §2023:13.18.40.5 GR7  (Editing rules)
      *> §2023:13.18.32.4 GR2: "the data is aligned at the rightmost
      *>   character position ... with ... space fill for the
      *>   leftmost character positions."
      *>   OK  §2023:13.18.32.4 GR2  (General rules)
      *> §2023:13.18.8.4 GR1: "the content of the data item is set to all
      *>   spaces when the item is a receiving operand and the value
      *>   being stored is zero."
      *>   OK  §2023:13.18.8.4 GR1  (General rules)
      *> §2023:13.18.52.4 GR6b SIGN ... SEPARATE: "The operational signs
      *>   for positive and negative are the basic special
      *>   characters '+' and '-', respectively." (6 a): the sign is
      *>   the leading character position.)
      *>   OK  §2023:13.18.52.4 GR6b  (General rules)
      *> §2023:14.6.8.5: alphanumeric receiving data is "aligned at the
      *>   leftmost character position in the data item with space
      *>   fill or truncation to the right".
      *>   OK  §2023:14.6.8.5   (Receiving data items of categories ...)
      *>
      *> DERIVATION. A wrong implementation that applied a clause only
      *> to the first occurrence (or to none) changes the bracketed
      *> image of the whole table.
      *> E=[-005 007-005]  PIC -9(3): -5, 7, -5 each edited 4 chars.
      *> J=[   A  BC DEF]  JUSTIFIED RIGHT X(4): "A", "BC", "DEF" each
      *>                   right-aligned, space filled on the left.
      *> B=[   012   ]     BLANK WHEN ZERO 9(3): 0, 12, 0 -> spaces,
      *>                   012, spaces.
      *> S=[+000-004+025]  SIGN LEADING SEPARATE S9(3): 0, -4, 25.
      *> V=[ 510 0]        format 2, N = 3 occurrences of Z9: 5, 10, 0
      *>                   -> " 5", "10", " 0" (GR7: 3 occurrences).
      *> G6=[ABCDEFG]      GR4: F OCCURS 3 of X(2) is 6 characters, so
      *>                   G6 (F + F-T) is 7; "ABCDEFGH" is truncated
      *>                   on the right to 7.
      *> F3=[EF] FT=[G]    occurrence 3 is characters 5-6; F-T is 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 E  PIC -9(3) OCCURS 3 TIMES.
       01 G2.
          05 J  PIC X(4) JUSTIFIED RIGHT OCCURS 3 TIMES.
       01 G3.
          05 B  PIC 9(3) BLANK WHEN ZERO OCCURS 3 TIMES.
       01 G4.
          05 S  PIC S9(3) SIGN LEADING SEPARATE OCCURS 3 TIMES.
       01 N     PIC 9 VALUE 3.
       01 G5.
          05 V  PIC Z9 OCCURS 1 TO 4 TIMES DEPENDING ON N.
       01 G6.
          05 F  PIC X(2) OCCURS 3 TIMES.
          05 F-T PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -5 TO E (1).
           MOVE 7 TO E (2).
           MOVE -5 TO E (3).
           DISPLAY "E=[" G1 "]".
           MOVE "A" TO J (1).
           MOVE "BC" TO J (2).
           MOVE "DEF" TO J (3).
           DISPLAY "J=[" G2 "]".
           MOVE 0 TO B (1).
           MOVE 12 TO B (2).
           MOVE 0 TO B (3).
           DISPLAY "B=[" G3 "]".
           MOVE 0 TO S (1).
           MOVE -4 TO S (2).
           MOVE 25 TO S (3).
           DISPLAY "S=[" G4 "]".
           MOVE 5 TO V (1).
           MOVE 10 TO V (2).
           MOVE 0 TO V (3).
           DISPLAY "V=[" G5 "]".
           MOVE "ABCDEFGH" TO G6.
           DISPLAY "G6=[" G6 "]".
           DISPLAY "F3=[" F (3) "] FT=[" F-T "]".
           EXIT PROGRAM.
       END PROGRAM L1C20G.
      *>--- test
      *> id: pb5776_string_odo_group_receiver_maximum_length_2023
      *> rules: [GR-13.18.38.4-8]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5776 - §1985:VI.5.8.4 GR3b: when a group holding an OCCURS DEPENDING ON table whose object (data-name-1)
      *> is inside the group is a receiving item, "the maximum length of the group will be used" (§2023:13.18.38.4 GR8b
      *> the same). §1985:VI.6.25.4 GR1 makes identifier-3 the receiving item, GR4a moves characters with no space filling
      *> and GR8 changes only the positions referenced. H holds "5*****" (6 positions at the maximum), HN is then 1, and
      *> STRING "ab" at pointer 2 stores into positions 2 and 3 of the 6, so there is no overflow, H is "5ab***" and
      *> the pointer is 4. A table read at its current extent (2 positions) overflowed and blanked the rest.
      *> The second STRING sends 6 characters from pointer 2 into the 5 positions left: that overflows by GR8a, stores
      *> the first 5 characters ("5abcde") and leaves the pointer at 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5776A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H.
          05 HN PIC 9.
          05 HE PIC X OCCURS 1 TO 5 TIMES DEPENDING ON HN.
       01 PTR PIC 99.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO HN.
           MOVE "5*****" TO H.
           MOVE 1 TO HN.
           MOVE 2 TO PTR.
           STRING "ab" DELIMITED BY SIZE INTO H WITH POINTER PTR
               ON OVERFLOW DISPLAY "A OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A NO OVERFLOW"
           END-STRING.
           MOVE 5 TO HN.
           DISPLAY "A H=[" H "] PTR=" PTR.
           MOVE "5*****" TO H.
           MOVE 1 TO HN.
           MOVE 2 TO PTR.
           STRING "abcdef" DELIMITED BY SIZE INTO H WITH POINTER PTR
               ON OVERFLOW DISPLAY "B OVERFLOW"
               NOT ON OVERFLOW DISPLAY "B NO OVERFLOW"
           END-STRING.
           MOVE 5 TO HN.
           DISPLAY "B H=[" H "] PTR=" PTR.
           GOBACK.
       END PROGRAM PB5776A.
      *>--- test
      *> id: pb202_odo_refmod_group_direction
      *> rules: [GR-13.18.38.4-8, FMT-8.4.3.3.2]
      *> accept: [85]
      *>---
      *> kb/Work PB202. ISO 1989:2023 13.18.38.4 GR8 decides how much of an occurs-depending group an operation
      *> uses, and the two arms AGREE on the sending side: GR8a (data-name-1 outside the group) and GR8b (data-name-1
      *> "included in the same group and the group data item is referenced as a sending operand") both use "only
      *> that part of the table area that is specified by the value of the data item referenced by data-name-1".
      *> Only a RECEIVING operand splits: GR8b "If the group is a receiving operand, the maximum length of the group
      *> will be used." 8.4.3.3.4 GR5 makes a reference-modified group "a subset of the data item referenced by
      *> identifier-1", so G(4:) READ is the group as a sending operand, and GR5c with length omitted runs to "the
      *> rightmost position of the data item referenced by identifier-1" - the CURRENT extent 1 + 2 x 3 = 7.
      *>   R1 = 2cccddd  G(1:7), depending INSIDE, count 2.
      *>   R2 = cddd     G(4:) stops at the current extent (the unused area holds eee fff ggg).
      *>   R3 = cddd     H(3:), the depending-OUTSIDE control (GR8a): extent 2 x 3 = 6.
      *>   R4 = 2cccddd  the whole-group MOVE, which always took the current extent.
      *> RECEIVING: MOVE "XYZXYZXYZ" TO G(2:9) at count 2 - GR8b gives the receiver the MAXIMUM length 16, so
      *> positions 2-10 take the value and positions 11-16 (fff ggg) are outside the unique data item and
      *> unmodified; raising the count to 5 shows the whole group:
      *>   R5 = 5XYZXYZXYZfffggg
      *> Before the fix R2 read cdddeee (the maximum image, into the unused table area).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB202ODORMDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 NN PIC 9 VALUE 5.
          05 GT OCCURS 1 TO 5 TIMES DEPENDING ON NN PIC X(3).
       01 MM PIC 9 VALUE 5.
       01 H.
          05 HT OCCURS 1 TO 5 TIMES DEPENDING ON MM PIC X(3).
       01 OUT7 PIC X(7).
       PROCEDURE DIVISION.
       P1.
           MOVE "ccc" TO GT (1)  MOVE "ddd" TO GT (2)
           MOVE "eee" TO GT (3)  MOVE "fff" TO GT (4)
           MOVE "ggg" TO GT (5)
           MOVE "ccc" TO HT (1)  MOVE "ddd" TO HT (2)
           MOVE "eee" TO HT (3)
           MOVE 2 TO NN  MOVE 2 TO MM
           DISPLAY "R1=" G (1:7)
           DISPLAY "R2=" G (4:)
           DISPLAY "R3=" H (3:)
           MOVE G TO OUT7
           DISPLAY "R4=" OUT7
           MOVE "XYZXYZXYZ" TO G (2:9)
           MOVE 5 TO NN
           DISPLAY "R5=" G
           EXIT PROGRAM.
       END PROGRAM PB202ODORMDIR.
      *>--- test
      *> id: l1c20_odo_record_varying_no_depending
      *> rules: [GR-13.18.38.4-9]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.4 GR9 — a format 2 OCCURS record under RECORD
      *> VARYING without DEPENDING: WRITE, REWRITE and RELEASE size the
      *> record from data-name-1 of the OCCURS clause.
      *>
      *> THE RULES.
      *> §2023:13.18.38.4 GR9: "If format 2 is specified in a record
      *>   description entry and the associated file description or
      *>   sort-merge description entry contains the VARYING phrase of
      *>   the RECORD clause, the records are variable length. If the
      *>   DEPENDING ON phrase of the RECORD clause is not specified,
      *>   the content of the data item referenced by data-name-1 of
      *>   the OCCURS clause shall be set to the number of occurrences
      *>   to be written before the execution of any RELEASE,
      *>   REWRITE, or WRITE statement referencing that record
      *>   description entry."
      *>   OK  §2023:13.18.38.4 GR9  (General rules)
      *> §2023:13.18.43.4 GR13c: with no data-name-1 and a
      *>   variable-occurrence item, the size is "the sum of the fixed
      *>   portion and that portion of the table described by the
      *>   number of occurrences at the time of execution of the
      *>   output statement".
      *>   OK  §2023:13.18.43.4 GR13c  (General rules)
      *> §2023:13.18.43.4 GR15: with data-name-1, after a READ "the
      *>   contents of the data item referenced by data-name-1 will
      *>   indicate the number of bytes in the record just read".
      *>   OK  §2023:13.18.43.4 GR15  (General rules)
      *> §2023:14.9.35.4 GR16 (record sequential): if the record's size "is
      *>   not equal to the number of bytes in the record being
      *>   replaced, the execution of the REWRITE statement is
      *>   unsuccessful and the I-O status in the rewrite file
      *>   connector is set to '44'".
      *>   OK  §2023:14.9.35.4 GR16  (General rules)
      *> §2023:14.9.40.4 GR15b: with GIVING, "the size of any record
      *>   written to file-name-3 is the size of that record when it
      *>   was read from file-name-1" (the sort file, here fed by
      *>   RELEASE).
      *>   OK  §2023:14.9.40.4 GR15  (General rules)
      *>
      *> DERIVATION (size = 1 byte of FN/SN + 1 byte per occurrence).
      *> WRITE FN=1 "A" -> 2 bytes; FN=3 "BBB" -> 4; FN=6 "CCCCCC" -> 7.
      *> REWRITE of record 2 with FN still 3 (FC(2) now "X"): 4 = 4
      *>   bytes -> RW1=00. REWRITE of record 3 with FN set to 5:
      *>   6 bytes, record being replaced has 7 -> RW2=44 and the
      *>   record is unchanged (the empty USE procedure lets the run
      *>   continue).
      *> READ back through FI (DEPENDING ON RL, GR15):
      *>   W  2 [1A] / W  4 [3BXB] / W  7 [6CCCCCC].
      *> RELEASE SN=4 "DDDD" (5 bytes), SN=1 "E" (2), SN=2 "FF" (3);
      *>   SORT ascending SN GIVING FG, read back through FJ:
      *>   G  2 [1E] / G  3 [2FF] / G  5 [4DDDD].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FO ASSIGN TO "L1C20I1.DAT" FILE STATUS IS ST.
           SELECT FI ASSIGN TO "L1C20I1.DAT".
           SELECT SW ASSIGN TO "L1C20IW.TMP".
           SELECT FG ASSIGN TO "L1C20I2.DAT".
           SELECT FJ ASSIGN TO "L1C20I2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD FO RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS.
       01 FR.
          05 FN PIC 9.
          05 FC PIC X OCCURS 1 TO 6 TIMES DEPENDING ON FN.
       FD FI RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS
             DEPENDING ON RL.
       01 IR PIC X(7).
       SD SW RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS.
       01 SR.
          05 SN PIC 9.
          05 SC PIC X OCCURS 1 TO 6 TIMES DEPENDING ON SN.
       FD FG RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS.
       01 GR7 PIC X(7).
       01 GR2 PIC X(2).
       FD FJ RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS
             DEPENDING ON RL.
       01 JR PIC X(7).
       WORKING-STORAGE SECTION.
       01 ST  PIC XX.
       01 RL  PIC 99.
       01 K   PIC 9.
       01 EOF PIC X.
       01  RL-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FO-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FO.
       FO-ERR-P.
           EXIT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT FO.
           MOVE 1 TO FN.
           MOVE "A" TO FC (1).
           WRITE FR.
           MOVE 3 TO FN.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
               MOVE "B" TO FC (K)
           END-PERFORM.
           WRITE FR.
           MOVE 6 TO FN.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 6
               MOVE "C" TO FC (K)
           END-PERFORM.
           WRITE FR.
           CLOSE FO.
           OPEN I-O FO.
           READ FO.
           READ FO.
           MOVE "X" TO FC (2).
           REWRITE FR.
           DISPLAY "RW1=" ST.
           READ FO.
           MOVE 5 TO FN.
           REWRITE FR.
           DISPLAY "RW2=" ST.
           CLOSE FO.
           OPEN INPUT FI.
           MOVE "N" TO EOF.
           PERFORM UNTIL EOF = "Y"
               READ FI
                   AT END MOVE "Y" TO EOF
                   NOT AT END
                   MOVE RL TO RL-E
                   DISPLAY "W " RL-E " [" IR (1:RL) "]"
               END-READ
           END-PERFORM.
           CLOSE FI.
           SORT SW ON ASCENDING KEY SN
               INPUT PROCEDURE IS REL-S
               GIVING FG.
           OPEN INPUT FJ.
           MOVE "N" TO EOF.
           PERFORM UNTIL EOF = "Y"
               READ FJ
                   AT END MOVE "Y" TO EOF
                   NOT AT END
                   MOVE RL TO RL-E
                   DISPLAY "G " RL-E " [" JR (1:RL) "]"
               END-READ
           END-PERFORM.
           CLOSE FJ.
           EXIT PROGRAM.
       REL-S SECTION.
       R-1.
           MOVE 4 TO SN.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
               MOVE "D" TO SC (K)
           END-PERFORM.
           RELEASE SR.
           MOVE 1 TO SN.
           MOVE "E" TO SC (1).
           RELEASE SR.
           MOVE 2 TO SN.
           MOVE "F" TO SC (1).
           MOVE "F" TO SC (2).
           RELEASE SR.
       END PROGRAM L1C20I.
      *>--- test
      *> id: pb1260-table-needs-eight-subscripts
      *> rules: [SR-13.18.38.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB1260 - ISO 13.18.38.3 SR10: an OCCURS clause may be
      *>   subordinate to another "as long as the number of subscripts
      *>   required does not exceed seven"; 8.4.2.3.3 SR3: a maximum of
      *>   seven subscripts. A8 below is the eighth dimension.
      *> cite.py --check 13.18.38.3 "as long as the number of subscripts
      *>   required does not exceed seven" -> OK  13.18.38.3 10)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1260C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          02 A1 OCCURS 2.
           03 A2 OCCURS 2.
            04 A3 OCCURS 2.
             05 A4 OCCURS 2.
              06 A5 OCCURS 2.
               07 A6 OCCURS 2.
                08 A7 OCCURS 2.
                 09 A8 PIC X OCCURS 2.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb201-odo-depending-not-integer
      *> rules: [SR-13.18.38.3-17]
      *> portable: unverified
      *>---
      *> kb/Work PB201 - THE GUARD THAT KEEPS THE SECOND EMITTER'S CARRIER CLAIM
      *> TRUE. RuntimeApi.TableOcc renders the OCCURS DEPENDING current-count read
      *> at CODEGEN time, from a Place, so unlike the subscript renderer it cannot
      *> decline a carrier and re-route to D18 - the capability has to be present
      *> for every carrier that can reach it. That set is bounded by exactly one
      *> rule: ISO 13.18.38.3 rule 17, "Data-name-1 shall describe an integer".
      *> With rule 17 enforced, data-name-1 is a non-float, scale-0 numeric item,
      *> so its carrier is long / Int128 / ulong / UInt128 (or the string image a
      *> whole-group promotion may select) - and CobolTable.Occ declares a
      *> parameter for every one of them. Were rule 17 to stop firing, a COMP-2 or
      *> a PIC 9V9 control item would reach Occ with a double / scaled carrier and
      *> the backend would fail with the same CS1503 this item is about.
      *> N-FRAC is numeric and non-float but SCALE 1, so it does not describe an
      *> integer and is rejected at every edition - OCCURS DEPENDING is COBOL-85
      *> and rule 17 has no introduction axis and no dialect gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB201N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-FRAC PIC 9V9 VALUE 2.0.
       01 G.
          05 T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N-FRAC.
       01 R PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AB" TO G
           MOVE G TO R
           STOP RUN.
