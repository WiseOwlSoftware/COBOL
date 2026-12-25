*>--- conformance-case
*> id: pb856_inspect_national_identifier_operands
*> rules: [SR-14.9.22.3-1, SR-14.9.22.3-2, 2002-SR-14.8.21.2-2,
*>    2014-SR-14.9.21.2-1, 2014-GR-14.9.21.3-3, 2014-GR-14.9.21.3-5,
*>    2014-SR-14.9.21.2-2, 2002-GR-14.8.21.3-4, 2002-GR-14.8.21.3-2, 2014-GR-14.9.21.3-4,
*>    2002-SR-14.8.21.2-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> kb/Work PB856 — ISO 14.9.22.3 SR2: "Identifier-3, ... , identifier-n shall reference an elementary item
      *> described implicitly or explicitly as usage display or national." The NATIONAL half of the rule was never
      *> written: a national identifier operand drew COBOL0847 quoting the rule that admits it. Every operand
      *> position reads the one predicate now, and each is exercised with a national identifier (SR4 keeps the
      *> whole operand set national, so identifier-1 is national too). Expected values by 14.9.22.4:
      *>   TALLYING FOR ALL NA over "ABABA"                  -> 3   (GR12 a: one per match)
      *>   TALLYING FOR CHARACTERS BEFORE INITIAL NB         -> 1   (GR8 e, bounded by BEFORE: only "A")
      *>   REPLACING ALL NA BY NB                            -> BBBBB
      *>   CONVERTING NA TO NZ                               -> ZBZBZ
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB856POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS PIC N(5) VALUE N"ABABA".
       01 NR PIC N(5) VALUE N"ABABA".
       01 NC PIC N(5) VALUE N"ABABA".
       01 NA PIC N(1) VALUE N"A".
       01 NB PIC N(1) VALUE N"B".
       01 NZ PIC N(1) VALUE N"Z".
       01 CT PIC 9(3) VALUE 0.
       01 CB PIC 9(3) VALUE 0.
       01  CT-E PIC ZZ9.
       01  CB-E PIC ZZ9.
       01  NR-X PIC X(5).
       01  NC-X PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           INSPECT NS TALLYING CT FOR ALL NA
           INSPECT NS TALLYING CB FOR CHARACTERS BEFORE INITIAL NB
           INSPECT NR REPLACING ALL NA BY NB
           INSPECT NC CONVERTING NA TO NZ
           MOVE CT TO CT-E
           MOVE CB TO CB-E
           DISPLAY "CT=" CT-E " CB=" CB-E
           MOVE FUNCTION DISPLAY-OF(NR) TO NR-X
           MOVE FUNCTION DISPLAY-OF(NC) TO NC-X
           DISPLAY "NR=[" NR-X "] NC=[" NC-X "]"
           STOP RUN.
