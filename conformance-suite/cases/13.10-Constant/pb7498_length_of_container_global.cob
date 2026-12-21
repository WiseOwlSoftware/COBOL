      *>--- conformance-case
      *> id: pb7498_length_of_container_global
      *> rules: [GR-13.10.4-5, GR-13.10.4-6, GR-8.4.6.2.1-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7498 - a constant entry's LENGTH OF / BYTE-LENGTH OF
      *> operand may be a GLOBAL item of a containing program: "A global
      *> name may be referenced in the source element in which it is
      *> declared or in any source elements that are directly or
      *> indirectly contained within that source element" (cite.py
      *> --check "§2023:8.4.6.2.1 p2" -> OK; §2002:8.4.5.1 p2). It was
      *> refused with COBOL1547 "the data-name is not defined".
      *> Beside pb7498_constant_length_of_container_global, this test
      *> covers BYTE-LENGTH OF a GLOBAL group, a qualified and
      *> subscripted operand, and a GLOBAL item two containment levels
      *> out.
      *> An entry of the contained program of the same name is the
      *> referenced item even when it is described after the constant:
      *> "If the name is declared in source element B, the item in
      *> source element B is the referenced item" (OK §2023:8.4.6.2.1
      *> GR3a).
      *> DERIVATION (GR6: the LENGTH function's value, character
      *> positions; GR5: BYTE-LENGTH, a display item of class
      *> alphanumeric one byte per position):
      *>   C-NAME  LENGTH OF G-NAME, PIC X(5)                  -> 5
      *>   C-SHAD  LENGTH OF G-SHAD: MID's own PIC X(9), not
      *>           OUTER's PIC X(4)                            -> 9
      *>   W-BUF   PIC X(C-NAME), demanded during the walk     -> *****
      *>   C-REC   BYTE-LENGTH OF G-REC, X(3) + 3 x X(2)       -> 9
      *>   C-T     LENGTH OF G-T OF G-REC (1), PIC X(2)        -> 2
      *>   C-DEEP  in INNER, contained in MID contained in
      *>           OUTER: LENGTH OF G-REC                      -> 9
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-NAME  PIC X(5) VALUE "ABCDE" GLOBAL.
       01  G-SHAD  PIC X(4) GLOBAL.
       01  G-REC GLOBAL.
           05 G-F  PIC X(3).
           05 G-T  PIC X(2) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           CALL "MID"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-NAME CONSTANT AS LENGTH OF G-NAME.
       01  C-SHAD CONSTANT AS LENGTH OF G-SHAD.
       01  W-BUF  PIC X(C-NAME) VALUE ALL "*".
       01  C-REC  CONSTANT AS BYTE-LENGTH OF G-REC.
       01  C-T    CONSTANT AS LENGTH OF G-T OF G-REC (1).
       01  G-SHAD PIC X(9).
       PROCEDURE DIVISION.
           DISPLAY "MID " C-SHAD " " C-NAME " [" W-BUF "] "
               C-REC " " C-T
           CALL "INNER"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-DEEP CONSTANT AS LENGTH OF G-REC.
       PROCEDURE DIVISION.
           DISPLAY "INNER " C-DEEP
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM MID.
       END PROGRAM OUTER.
