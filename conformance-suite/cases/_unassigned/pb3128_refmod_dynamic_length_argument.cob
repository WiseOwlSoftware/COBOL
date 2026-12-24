*>--- conformance-case
*> id: pb3128_refmod_dynamic_length_argument
*> rules: []
*> accept: [2014]
*> requires: [2014-A.4.4]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB3128 - a REFERENCE-MODIFIED slice of a DYNAMIC LENGTH item is a legal argument whose
      *> extent is known only at run time. 8.5.1.10.4: "A dynamic-length elementary item that is used as
      *> a sending operand or is reference-modified is treated as a fixed-length data item whose length
      *> is the dynamic-length elementary item's current length" (OK 8.5.1.10.4), and 8.5.1.10.1 bounds
      *> that length by the item's maximum size, the smallest of the LIMIT and "the maximum permitted by
      *> the implementor" (OK 8.5.1.10.1). 14.8.2.2 rule 1 bounds a group formal by the argument's bytes
      *> (OK 14.8.2.2 1)), measured for a run-time slice by its MAXIMUM extent (docs/conformance
      *> D-RM1 a)): D has no LIMIT, so every group formal is admitted at compile time (the LIMIT 3 twin is refused:
      *> pb3128-refmod-dynamic-limit-below-group-formal). An ANY LENGTH formal takes the evaluated length
      *> (13.18.2.4 GR1 b)), and through a universal reference the evaluated length decides whether the slice matches
      *> an elementary formal (docs/conformance D-RM1).
      *> DERIVATION (D = "ABCDEFGHIJ", current length 10, before each leg; each callee displays its formal, then moves
      *> "wxyz" to it; D keeps its length 10 - the stores are into slices):
      *>   CALL AS NESTED, a 4-character group      D(1:N) N=6 -> NG:ABCD|  d=wxyzEFGHIJ|10
      *>   typed, ANY LENGTH, 6 positions           D(1:N) N=6 -> TA:ABCDEF|  d=wxyz  GHIJ|10
      *>   typed, ANY LENGTH, 8 positions           D(3:)      -> TA:CDEFGHIJ|  d=ABwxyz    |10
      *>   typed, ANY LENGTH, 2 positions           D(1:N) N=2 -> TA:AB|  d=wxCDEFGHIJ|10
      *>   universal, PIC X(6), 6 positions         D(N:) N=5  -> TF:EFGHIJ|  d=ABCDwxyz  |10
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3128DL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C3128DL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T  USAGE OBJECT REFERENCE C3128DL.
       01 U  USAGE OBJECT REFERENCE.
       01 D  PIC X DYNAMIC LENGTH.
       01 N  PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C3128DL "NEW" RETURNING T
           SET U TO T
           MOVE "ABCDEFGHIJ" TO D
           MOVE 6 TO N
           CALL "PB3128NG" AS NESTED USING D(1:N)
           DISPLAY "d=" D "|" FUNCTION LENGTH(D)
           MOVE "ABCDEFGHIJ" TO D
           INVOKE T "TA" USING D(1:N)
           DISPLAY "d=" D "|" FUNCTION LENGTH(D)
           MOVE "ABCDEFGHIJ" TO D
           INVOKE T "TA" USING D(3:)
           DISPLAY "d=" D "|" FUNCTION LENGTH(D)
           MOVE "ABCDEFGHIJ" TO D
           MOVE 2 TO N
           INVOKE T "TA" USING D(1:N)
           DISPLAY "d=" D "|" FUNCTION LENGTH(D)
           MOVE "ABCDEFGHIJ" TO D
           MOVE 5 TO N
           INVOKE U "TF" USING D(N:)
           DISPLAY "d=" D "|" FUNCTION LENGTH(D)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3128NG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LG1 PIC X(4).
       PROCEDURE DIVISION USING LG.
           DISPLAY "NG:" LG "|"
           MOVE "wxyz" TO LG
           GOBACK.
       END PROGRAM PB3128NG.
       END PROGRAM PB3128DL.

       IDENTIFICATION DIVISION.
       CLASS-ID. C3128DL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS C3128DL.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LA.
           DISPLAY "TA:" LA "|"
           MOVE "wxyz" TO LA.
       END METHOD TA.
       METHOD-ID. TF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(6).
       PROCEDURE DIVISION USING LA.
           DISPLAY "TF:" LA "|"
           MOVE "wxyz" TO LA.
       END METHOD TF.
       END OBJECT.
       END CLASS C3128DL.
