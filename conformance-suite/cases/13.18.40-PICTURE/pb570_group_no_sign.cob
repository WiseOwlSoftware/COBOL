*>--- conformance-case
*> id: pb570_group_no_sign
*> rules: [SR-13.18.40.3-31, GR-13.18.60.4-11, DOC-A.3-23]
*> accept: {from: 2023}
*> requires: [A.3-23]
*> source-format: free
*>---
      *> ISO/IEC 1989:2023 §2023:13.18.60.4 GR1 + GR11 — the USAGE clause's WITH NO SIGN phrase reaches an elementary
      *> item BY GROUP INHERITANCE exactly as it does when the entry writes the clause itself. GR1: "If the USAGE
      *> clause is specified or implied at a group level, it applies only to each elementary item in the group";
      *> GR11: "If the WITH NO SIGN phrase is specified the representation of the data item in the storage of the
      *> computer reserves no storage for representing any sign value ... the data item is always considered to
      *> have a zero, or positive value". The phrase is part of the clause, not a clause of its own — §2023:13.18.60.2
      *> prints it inside one alternative, `PACKED-DECIMAL [ WITH NO SIGN ]` — so it travels wherever that clause
      *> travels: down the group (EG, and EG2 two levels down), through a TYPE reference to a TYPEDEF that wrote
      *> it (§2023:13.18.57.4 GR1), and through the §2023:13.18.49.4 GR3 SAME-AS ancestor transform (SA).
      *> Widths DERIVED FROM THE RULE, not measured: PACKED-DECIMAL packs two digits per byte, so NO SIGN, reserving no
      *> sign storage, is ceil(n/2) bytes: 9(4) 2, 9(6) 3. The size of an item that has a sign is the implementor's, so EP
      *> and HL are compared with ES, the elementary item of the same description, and with EL, which is shorter.
      *> H shows the "nearest enclosing clause" half of GR1: H, a group of a group without a USAGE clause, writes the
      *> plain PACKED-DECIMAL clause, so HL takes H's clause, storage for the sign included. H may not write it under a
      *> WITH NO SIGN group (§2023:13.18.60.3 SR2, pb7880-usage-packed-under-no-sign-group).
      *> Before kb/Work PB570 the phrase was read from the ENTRY'S OWN usageClause and adjudicated against the
      *> entry's own PICTURE, which a group header has not got: every inherited item kept the SIGNED layout with
      *> no diagnostic, so EG measured 3 against EL's 2 for one and the same description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB570NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TT TYPEDEF USAGE PACKED-DECIMAL WITH NO SIGN.
           05  TX  PIC 9(4).
       01  GRP USAGE PACKED-DECIMAL WITH NO SIGN.
           05  EG   PIC 9(4).
           05  SUBG.
               10  EG2  PIC 9(6).
       01  GPLAIN USAGE PACKED-DECIMAL.
           05  EP   PIC S9(4).
       01  GN.
           05  H    USAGE PACKED-DECIMAL.
               10  HL   PIC S9(4).
       01  EL  PIC 9(4) PACKED-DECIMAL WITH NO SIGN.
       01  ES  PIC S9(4) PACKED-DECIMAL.
       01  RT  TYPE TT.
       01  SA  SAME AS EG.
01  EG-E PIC ZZZ9.
01  FN-BYTE-LENGTH-E1 PIC ZZZZZZZZ9.
01  FN-BYTE-LENGTH-E2 PIC ZZZZZZZZ9.
01  FN-BYTE-LENGTH-E5 PIC ZZZZZZZZ9.
01  FN-BYTE-LENGTH-E6 PIC ZZZZZZZZ9.
01  FN-BYTE-LENGTH-E7 PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -42 TO EG
           MOVE EG TO EG-E
           MOVE FUNCTION BYTE-LENGTH (EG) TO FN-BYTE-LENGTH-E1
           DISPLAY "EG=" FN-BYTE-LENGTH-E1 " V=" EG-E
           MOVE FUNCTION BYTE-LENGTH (EG2) TO FN-BYTE-LENGTH-E2
           DISPLAY "EG2=" FN-BYTE-LENGTH-E2
           IF FUNCTION BYTE-LENGTH (EP) = FUNCTION BYTE-LENGTH (ES)
              AND FUNCTION BYTE-LENGTH (EP) > FUNCTION BYTE-LENGTH (EL)
               DISPLAY "EP HAS A SIGN"
           ELSE
               DISPLAY "EP HAS NO SIGN"
           END-IF
           IF FUNCTION BYTE-LENGTH (HL) = FUNCTION BYTE-LENGTH (ES)
              AND FUNCTION BYTE-LENGTH (HL) > FUNCTION BYTE-LENGTH (EL)
               DISPLAY "HL HAS A SIGN"
           ELSE
               DISPLAY "HL HAS NO SIGN"
           END-IF
           MOVE FUNCTION BYTE-LENGTH (EL) TO FN-BYTE-LENGTH-E5
           DISPLAY "EL=" FN-BYTE-LENGTH-E5
           MOVE FUNCTION BYTE-LENGTH (TX OF RT) TO FN-BYTE-LENGTH-E6
           DISPLAY "TX=" FN-BYTE-LENGTH-E6
           MOVE FUNCTION BYTE-LENGTH (SA) TO FN-BYTE-LENGTH-E7
           DISPLAY "SA=" FN-BYTE-LENGTH-E7
           STOP RUN.
