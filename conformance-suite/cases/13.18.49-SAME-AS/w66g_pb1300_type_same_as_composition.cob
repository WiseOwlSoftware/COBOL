*>--- conformance-case
*> id: w66g_pb1300_type_same_as_composition
*> rules: [GR-13.18.49.4-3, GR-13.18.49.4-5, GR-13.18.57.4-1,
*>    GR-13.18.57.4-3, 2014-GR-13.18.57.3-3, 2014-FMT-13.16.1,
*>    2014-GR-13.18.49.3-3, 2014-GR-13.18.49.3-5, 2014-SR-13.18.52.2-1]
*> accept: [2002, 2014]
*> requires: [2002-B.3-3, 2014-A.3-9]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: the SA, E and ES lines show which USAGE SAME AS carries only through BYTE-LENGTH, and a
*>   byte size is the implementor's: the representation of BINARY (§2002:13.16.58.3 GR4) and the size of a
*>   DISPLAY character (GR7) and of a national character (GR8).
      *> TYPE and SAME AS transfer the WHOLE described clause set,
      *> including BASED and a VALUE-implied PICTURE, and SAME AS takes
      *> a group's USAGE and SIGN only from the group kinds its rules
      *> name.
      *> §2002:13.16.55.3 GR1: TYPE codes the type's description in
      *>   place, "excluding the level-number, name, alignment, and the
      *>   GLOBAL, SELECT WHEN, and TYPEDEF clauses specified for
      *>   type-name-1"; §2002:13.16.56.3 GR3: "All other data
      *>   description clauses and subordinate data descriptions are
      *>   assumed by data defined using the type-name".
      *> §2002:13.16.47.3 GR1: SAME AS does the same, "excluding the
      *>   level-number, name, and the EXTERNAL, GLOBAL, REDEFINES, and
      *>   SELECT WHEN clauses specified for data-name-1".
      *> §2002:13.14.2 SR9: "The PICTURE clause may be omitted for an
      *>   elementary item when an alphanumeric, boolean, or national
      *>   literal is specified" in its VALUE clause; it is then
      *>   PICTURE X(length) for an alphanumeric literal.
      *> §2002:13.16.47.3 GR3: "If an alphanumeric group item or
      *>   strongly-typed group item to which data-name-1 is subordinate
      *>   contains a USAGE clause", the subject of the entry takes that
      *>   USAGE clause.
      *> §2002:13.16.47.3 GR5: "If an alphanumeric group item, national
      *>   group item, or strongly-typed group item to which data-name-1
      *>   is subordinate contains a SIGN clause", the subject of the
      *>   entry takes that SIGN clause.
      *> DERIVATION:
      *>  BASED is in neither exclusion list, so X (TYPE T, T BASED)
      *>  and S (SAME AS B, B BASED) are based: after SET ADDRESS OF they
      *>  ARE Y's storage -> X=[HELLO]; MOVE "WORLD" TO X -> Y=[WORLD];
      *>  S=[WORLD].
      *>  U is VALUE "ABCD" with no PICTURE; W and V (TYPE U, no VALUE of
      *>  their own) take that VALUE clause and so PICTURE X(4) ->
      *>  W=[ABCD] LEN 4, V=[ABCD] LEN 4.
      *>  TG's member M is VALUE "XY", PICTURE X(2); R reproduces the
      *>  group with N = 7 -> R=[XY7] LEN 3.
      *>  U2 is VALUE "AB"; W2 (TYPE U2) -> W2=[AB] LEN 2.
      *>  AE is under an ALPHANUMERIC group with USAGE BINARY, so GR3
      *>  gives SA that usage: PIC 9(4) BINARY -> BYTE-LENGTH 02 in
      *>  WiseOwl COBOL.
      *>  E is under H, a group subordinate to the GROUP-USAGE NATIONAL
      *>  group G, so H is a national group (§2002:13.16.27.2 SR3) and
      *>  GR3 does not carry its USAGE: ES is E's own PIC 9(3), usage
      *>  display -> BYTE-LENGTH 03 (E itself is national: 06).
      *>  NE is under the national group NG with SIGN LEADING SEPARATE;
      *>  GR5 names national groups, so NS is PIC S9(3) SIGN LEADING
      *>  SEPARATE, and a separate sign is counted in its size
      *>  (§2002:13.16.38.3 GR13d) -> FUNCTION LENGTH (NS) = 4.
      *> Each FUNCTION LENGTH and BYTE-LENGTH result is moved to an
      *> unsigned DISPLAY item before DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W66GPB13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF BASED PIC X(5).
       01  X TYPE T.
       01  B BASED PIC X(5).
       01  S SAME AS B.
       01  Y               PIC X(5) VALUE "HELLO".
       01  U TYPEDEF VALUE "ABCD".
       01  W TYPE U.
       01  V TYPE U.
       01  TG TYPEDEF.
           05  M VALUE "XY".
           05  N           PIC 9 VALUE 7.
       01  R TYPE TG.
       01  U2 TYPEDEF VALUE "AB".
       01  W2 TYPE U2.
       01  A USAGE BINARY.
           05  AE          PIC 9(4).
       01  SA SAME AS AE.
       01  G GROUP-USAGE NATIONAL.
           05  H USAGE NATIONAL.
               10  E       PIC 9(3).
       01  ES SAME AS E.
       01  NG GROUP-USAGE NATIONAL SIGN LEADING SEPARATE.
           05  NE          PIC S9(3).
       01  NS SAME AS NE.
       01  L               PIC 9.
       01  BL              PIC 99.
       01  BL2             PIC 99.
       PROCEDURE DIVISION.
           SET ADDRESS OF X TO ADDRESS OF Y.
           DISPLAY "X=[" X "]".
           MOVE "WORLD" TO X.
           DISPLAY "Y=[" Y "]".
           SET ADDRESS OF S TO ADDRESS OF Y.
           DISPLAY "S=[" S "]".
           MOVE FUNCTION LENGTH(W) TO L.
           DISPLAY "W=[" W "] LEN " L.
           MOVE FUNCTION LENGTH(V) TO L.
           DISPLAY "V=[" V "] LEN " L.
           MOVE FUNCTION LENGTH(R) TO L.
           DISPLAY "R=[" R "] LEN " L.
           MOVE FUNCTION LENGTH(W2) TO L.
           DISPLAY "W2=[" W2 "] LEN " L.
           MOVE FUNCTION BYTE-LENGTH(SA) TO BL.
           DISPLAY "SA " BL.
           MOVE FUNCTION BYTE-LENGTH(E) TO BL.
           MOVE FUNCTION BYTE-LENGTH(ES) TO BL2.
           DISPLAY "E " BL " ES " BL2.
           MOVE FUNCTION LENGTH(NS) TO L.
           DISPLAY "NS LEN " L.
           STOP RUN.
