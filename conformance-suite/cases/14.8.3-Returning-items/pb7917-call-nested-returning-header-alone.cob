      *>--- conformance-case
      *> id: pb7917-call-nested-returning-header-alone
      *> rules: [SR-14.8.3.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7917. "A returning item shall be specified in the
      *> activating statement if and only if a returning item is
      *> specified in the procedure division header of the activated
      *> element" (§2023:14.8.3.1, §2014:14.8.2, §2002:14.7.2).
      *> The header specifies a returning item, the CALL does not.
      *> The called program is known at compile time (AS NESTED), so
      *> the source is refused, at 2002, 2014 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB7917B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "NEGPB7917BS" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB7917BS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           GOBACK.
       END PROGRAM NEGPB7917BS.
       END PROGRAM NEGPB7917B.
