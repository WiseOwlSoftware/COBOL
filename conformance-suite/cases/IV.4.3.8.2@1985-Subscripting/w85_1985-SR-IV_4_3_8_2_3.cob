      *>--- conformance-case
      *> id: w85_1985-SR-IV_4_3_8_2_3
      *> rules: [1985-SR-IV.4.3.8.2.3-1, 1985-SR-IV.4.3.8.2.3-2,
      *>    1985-SR-IV.4.3.8.2.3-3, 1985-SR-IV.4.3.8.2.3-4,
      *>    1985-SR-IV.4.3.8.2.3-6, 1985-SR-IV.4.3.8.2.3-7]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> Rows 1985-SR-IV.4.3.8.2.3-1, -2, -3, -4, -6 and -7
      *>   (subscripting): one program of the legal forms,
      *>   each leg using the form a rule governs.
      *> SR1 §1985:IV.4.3.8.2.3 SR1: "The data description
      *>   entry containing data-name-1 or the data-name
      *>   associated with condition-name-1 must contain an
      *>   OCCURS clause or must be subordinate to a data
      *>   description entry which contains an OCCURS clause."
      *>   COL is subordinate to ROW, whose OCCURS clause
      *>   makes it a table element, and the condition-name
      *>   IS-G is associated with COL. SR2 §1985:IV.4.3.8.2.3
      *>   SR2: "When more than one subscript is required, the
      *>   subscripts are written in the order of successively
      *>   less inclusive dimensions of the table." COL (2, 3)
      *>   names ROW 2 then COL 3, two subscripts for two
      *>   OCCURS clauses. SR3 §1985:IV.4.3.8.2.3 SR3: "Index-
      *>   name-1 must correspond to a data description entry
      *>   in the hierarchy of the table being referenced
      *>   which contains an INDEXED BY phrase specifying that
      *>   index-name." RX is named in INDEXED BY of ROW and
      *>   CX of COL. SR6 §1985:IV.4.3.8.2.3 SR6: "Integer-1
      *>   may be signed and, if signed, it must be positive."
      *>   COL (+2, +2) uses positive signed integers. SR4
      *>   §1985:IV.4.3.8.2.3 SR4: "Each table element
      *>   reference must be subscripted except when such
      *>   reference appears:" the subject of a SEARCH (b) and
      *>   the KEY IS phrase (d) name the table element EL and
      *>   the key EK without subscripts. SR7
      *>   §1985:IV.4.3.8.2.3 SR7: "The subscript ALL may be
      *>   used only when the subscripted identifier is used
      *>   as a function argument" NV (ALL) is the argument of
      *>   FUNCTION MAX.
      *> Derivation. The table RAW holds the twelve letters A
      *>   to L as three rows of four: ABCD EFGH IJKL. A: COL
      *>   (2, 3) is the third letter of row 2, G. B: N is 2,
      *>   so COL (3, 1) is I. C: RX is 1 and CX is 2, so COL
      *>   (RX + 1, CX - 1) is COL (2, 1), E. D: COL (+2, +2)
      *>   is F. E: COL (2, 3) is G, so the condition IS-G (2,
      *>   3) is true. F: COL (1, 1) is A, so it is false. G:
      *>   the serial SEARCH starts at RX 1 and finds J, the
      *>   second letter of row 3, at RX 3. H: the keys of TB2
      *>   are 1 2 3 with values A B C; the key 2 gives B. I:
      *>   the largest of 4 8 3 is 8, shown in PIC ZZ9 as two
      *>   spaces and 8.
      *> How it can fail: a compiler that refuses a form
      *>   above, mis-orders the subscripts, or misapplies the
      *>   relative subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RAW   PIC X(12) VALUE "ABCDEFGHIJKL".
       01  TBL REDEFINES RAW.
           05  ROW OCCURS 3 TIMES INDEXED BY RX.
               10  COL PIC X OCCURS 4 TIMES INDEXED BY CX.
                   88  IS-G VALUE "G".
       01  RAWK  PIC X(6) VALUE "1A2B3C".
       01  TB2 REDEFINES RAWK.
           05  EL OCCURS 3 TIMES ASCENDING KEY IS EK INDEXED BY EX.
               10  EK PIC 9.
               10  EV PIC X.
       01  RAWN  PIC X(3) VALUE "483".
       01  TB3 REDEFINES RAWN.
           05  NV PIC 9 OCCURS 3 TIMES.
       01  N     PIC 9 VALUE 2.
       01  E-NU  PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A " COL (2, 3).
           DISPLAY "B " COL (N + 1, N - 1).
           SET RX TO 1.
           SET CX TO 2.
           DISPLAY "C " COL (RX + 1, CX - 1).
           DISPLAY "D " COL (+2, +2).
           IF IS-G (2, 3)
               DISPLAY "E TRUE"
           ELSE
               DISPLAY "E FALSE".
           IF IS-G (1, 1)
               DISPLAY "F TRUE"
           ELSE
               DISPLAY "F FALSE".
           SET RX TO 1.
           SEARCH ROW
               AT END DISPLAY "G NOT FOUND"
               WHEN COL (RX, 2) = "J" DISPLAY "G FOUND"
           END-SEARCH.
           SET EX TO 1.
           SEARCH ALL EL
               AT END DISPLAY "H NOT FOUND"
               WHEN EK (EX) = 2 DISPLAY "H " EV (EX)
           END-SEARCH.
           COMPUTE E-NU = FUNCTION MAX (NV (ALL)).
           DISPLAY "I " E-NU.
           STOP RUN.
