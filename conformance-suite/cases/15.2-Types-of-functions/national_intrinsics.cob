*>--- conformance-case
*> id: national_intrinsics
*> rules: [GR-15.2-3, AR-15.3-9, RV-15.26.4-1, RV-15.26.4-4, RV-15.66.4-1, RV-15.66.4-4,
*>    FMT-15.26.2, DOC-A.1-33, 2002-FMT-15.21.1, 2002-RV-15.53.3-1, 2002-RV-15.53.3-4,
*>    2014-DOC-A.3-32, 2014-DOC-A.1-31, 2014-GR-8.3.1.2.4.3-3,
*>    2014-GR-15.2-1, 2014-GR-15.2-3, 2014-AR-15.3-8, 2014-RV-15.61.3-1,
*>    2014-RV-15.61.3-4]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
      *> ISO §2023:15.26 DISPLAY-OF / §2023:15.66 NATIONAL-OF — the sanctioned national<->alphanumeric
      *> repertoire conversions (COBOL-2002 intrinsics; P10 national wave; PB59 identity landing).
      *> The implementor-defined correspondence is the Annex A.1 item-33 TOTAL UTF-16 IDENTITY
      *> (CONFORMANCE.md section 7): both repertoires are UTF-16 one code unit per position (item 188),
      *> so ANUM->NAT (§2023:15.66.4 RV1) and NAT->ANUM (§2023:15.26.4 RV1) both always correspond. No character
      *> lacks a correspondent, so the argument-2 substitution (§2023:15.26.4 RV2) and the implementor
      *> substitution + EC-DATA-CONVERSION (§2023:15.26.4 RV3) are vacuous BY DECLARATION — the SUB legs
      *> below prove the correspondence is total AND that argument-2 is accepted-and-inert. FUNCTION
      *> LENGTH over both results proves the §2023:15.26.4 RV4 / §2023:15.66.4 RV4 lengths (character positions).
      *> The wide character below is U+4E16 (CJK, caseless) — the source file and the expected
      *> output are UTF-8 (the standard display device writes UTF-8, CONFORMANCE.md item 59).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATINTRP10N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-SRC    PIC N(5) VALUE N"HELLO".
       01 N-WIDE   PIC N(3).
       01 N-DEST   PIC N(4).
       01 N-CMP    PIC N(2).
       01 A-SRC    PIC X(3) VALUE "XYZ".
       01 A-DEST   PIC X(6).
       01 LEN-R    PIC 9(2).
       01  LEN-R-E PIC Z9.
       01  N-DEST-E PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
      *> DISPLAY-OF format 1: national item -> alphanumeric (§2023:15.26.4 RV1, identity repertoire).
           MOVE FUNCTION DISPLAY-OF(N-SRC) TO A-DEST.
           DISPLAY "DOF=" A-DEST.
      *> NATIONAL-OF format 1: alphanumeric item -> national (§2023:15.66.4 RV1, widening).
           MOVE FUNCTION NATIONAL-OF(A-SRC) TO N-DEST.
           IF N-DEST = N"XYZ"
               MOVE "XYZ" TO N-DEST-E
           ELSE
               MOVE ALL "?" TO N-DEST-E
           END-IF
           DISPLAY "NOF=" N-DEST-E.
      *> Round trip over a literal, nested calls (§2023:8.4.3.2 — a function is an argument shape).
           MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF("AB")) TO A-DEST.
           DISPLAY "RT=" A-DEST.
      *> The NATIONAL-OF result IS category national (§2023:15.66.1): compares equal to an N"" literal.
           MOVE FUNCTION NATIONAL-OF("AB") TO N-CMP.
           IF N-CMP = N"AB" THEN DISPLAY "EQ=YES" ELSE DISPLAY "EQ=NO".
      *> A wide national character (U+4E16): under the item-33 total identity it HAS an
      *> alphanumeric correspondent (itself).
           MOVE N"A世B" TO N-WIDE.
      *> Argument-2 unspecified: r3 is vacuous under the total correspondence - identity, no EC.
           MOVE FUNCTION DISPLAY-OF(N-WIDE) TO A-DEST.
           DISPLAY "SUB1=" A-DEST.
      *> Argument-2 specified: accepted and inert - r2 has no character to substitute for.
           MOVE FUNCTION DISPLAY-OF(N-WIDE, "#") TO A-DEST.
           DISPLAY "SUB2=" A-DEST.
      *> Result lengths in character positions (§2023:15.50; §2023:15.26.4 RV4 / §2023:15.66.4 RV4).
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(N-SRC)) TO LEN-R.
           MOVE LEN-R TO LEN-R-E
           DISPLAY "LEN-D=" LEN-R-E.
           MOVE FUNCTION LENGTH(FUNCTION NATIONAL-OF(A-SRC)) TO LEN-R.
           MOVE LEN-R TO LEN-R-E
           DISPLAY "LEN-N=" LEN-R-E.
           STOP RUN.
