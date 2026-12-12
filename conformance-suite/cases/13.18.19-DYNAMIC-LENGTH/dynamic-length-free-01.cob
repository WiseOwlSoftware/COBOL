*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb695_dynamic_length_omitted
*> rules: [FMT-13.18.19.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> !! THE DYNAMIC LENGTH CLAUSE'S OPTIONAL WORDS, OMITTED (kb/Work PB695 family 2).
      *> ISO 13.18.19.2, read off the printed page (PDF p427 / folio 397). The format is
      *>     DYNAMIC LENGTH [ dynamic-length-structure-name-1 ] [ LIMIT IS integer-1 ]
      *> and the underlines fall on DYNAMIC and LIMIT ALONE. LENGTH and IS are printed plain, so
      *> 8.3.2.4.3 makes `DYNAMIC LIMIT 30` the same clause as `DYNAMIC LENGTH LIMIT IS 30`; WiseOwl COBOL
      *> required the LENGTH and answered COBOL0001. DYNAMIC stays the required anchor and heads no other
      *> data-description clause, so the relaxation adds no ambiguity, and the COBOL-2014 introduction
      *> gate keys on the CLAUSE context (VersionConformancePass.VisitDynamicLengthClause), not on the
      *> word - `--std 2002` still answers COBOL0900.
      *> 13.18.19.4 GR1 sets the minimum length to zero, so D-BARE is length 0 before the MOVE; GR2 makes
      *> integer-1 the maximum, and 3 <= 30 so the MOVE is exact. FUNCTION LENGTH of a dynamic-length item
      *> is its CURRENT length (15.50), hence LEN0=0 then LEN1=3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB695DYNL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-BARE          PIC X DYNAMIC.
       01  D-LIMIT         PIC X DYNAMIC LIMIT 30.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "LEN0=" FUNCTION LENGTH (D-BARE)
           MOVE "ABC" TO D-BARE
           DISPLAY "LEN1=" FUNCTION LENGTH (D-BARE)
           DISPLAY "VAL1=" D-BARE
           MOVE "WXYZ" TO D-LIMIT
           DISPLAY "LEN2=" FUNCTION LENGTH (D-LIMIT)
           DISPLAY "VAL2=" D-LIMIT
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB695DYNL.
*>--- test
*> id: dynamic_length_limit
*> rules: [GR-13.18.19.4-2, GR-14.9.25.4-8]
*> accept: [2014]
*> portable: unverified
*>---
      *> DYNAMIC LENGTH LIMIT (ISO 13.18.19.4 GR2 / 8.5.1.10.4): a receiving
      *> MOVE truncates on the RIGHT to the LIMIT with no padding. Also the
      *> VALUE initial length (8.6.4 — a VALUE clause defines the initial
      *> length) and an item WITHOUT a LIMIT phrase (the implementor-defined
      *> maximum, here unbounded within the native string).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-LENGTH-LIMIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-L  PIC X DYNAMIC LENGTH LIMIT IS 5.
       01 WS-U  PIC X DYNAMIC LENGTH VALUE "SEED".
       01 WS-N  PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHIJ" TO WS-L.
           DISPLAY "L[" WS-L "]".
           MOVE FUNCTION LENGTH(WS-L) TO WS-N.
           DISPLAY "LLEN=" WS-N.
           DISPLAY "U[" WS-U "]".
           MOVE FUNCTION LENGTH(WS-U) TO WS-N.
           DISPLAY "ULEN=" WS-N.
           MOVE "A VERY LONG UNBOUNDED STRING VALUE" TO WS-U.
           DISPLAY "U2[" WS-U "]".
           MOVE FUNCTION LENGTH(WS-U) TO WS-N.
           DISPLAY "U2LEN=" WS-N.
           GOBACK.
END PROGRAM DYN-LENGTH-LIMIT.
*>--- test
*> id: pb829-dynamic-length-structure-limit
*> rules: [SR-13.18.19.3-4, FMT-12.3.7.2]
*> portable: unverified
*>---
      *> kb/Work PB829 (finisher) - ISO 13.18.19.3 SR4: "If the LIMIT phrase and dynamic-structure-name-1
      *> are both specified, integer-1 shall not be greater than the maximum length associated with
      *> dynamic-length-structure-name-1."  DS-SS is SIGNED SHORT PREFIXED, whose length field holds at
      *> most 32767 (ISO 12.3.7.4 GR18's table), so LIMIT 40000 is COBOL2258.  Before the clause had a
      *> grammar the SPECIAL-NAMES entry was COBOL0001 and the reference "not yet supported" (COBOL1562).
      *> Below 2014 the clause is the dynamic-length-structure-2014 introduction gate (the version matrix).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829DX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-SS IS SIGNED SHORT PREFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH DS-SS LIMIT IS 40000.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
