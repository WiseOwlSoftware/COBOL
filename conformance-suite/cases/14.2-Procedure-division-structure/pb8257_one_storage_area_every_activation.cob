      *>--- conformance-case
      *> id: pb8257_one_storage_area_every_activation
      *> rules: [GR-14.2.3-8, 2014-GR-14.2.3-8, 2002-GR-14.1.3-8,
      *>    GR-8.4.3.4.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8257. §2023:14.2.3 GR8: "If the argument is passed
      *> by reference, the activated runtime element operates as if the
      *> formal parameter occupies the same storage area as the
      *> argument." One group is passed to both parameters, so a store
      *> through the first is read through the second: "new", never
      *> "old", which a copy of the group would hold. FUNCTION FNA
      *> (...) and FNA (...) are one reference: §2023:8.4.3.2.3 SR2
      *> makes the word FUNCTION optional for a function of the
      *> REPOSITORY paragraph. An inline invocation has the arguments
      *> of the INVOKE statement (§2023:8.4.3.4.4 GR1).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8257F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X.
          05 X1 PIC X(3).
       01 Z.
          05 Z1 PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X Z RETURNING Y.
       F-P.
           MOVE "new" TO X1.
           MOVE Z1 TO Y.
           GOBACK.
       END FUNCTION PB8257F.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8257C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X.
          05 X1 PIC X(3).
       01 Z.
          05 Z1 PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X Z RETURNING Y.
       M-P.
           MOVE "new" TO X1.
           MOVE Z1 TO Y.
           GOBACK.
       END METHOD MA.
       END FACTORY.
       END CLASS PB8257C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8257A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8257F
           CLASS PB8257C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 PIC X(3) VALUE "old".
       01 G2.
          05 PIC X(3) VALUE "old".
       01 G3.
          05 PIC X(3) VALUE "old".
       01 G4.
          05 PIC X(3) VALUE "old".
       01 G5.
          05 TE OCCURS 2.
             10 PIC X(3).
       01 R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION PB8257F (G1, G1) TO R.
           DISPLAY "FUNCTION " R " " G1.
           MOVE PB8257F (G2, G2) TO R.
           DISPLAY "NO WORD  " R " " G2.
           INVOKE PB8257C "MA" USING G3 G3 RETURNING R.
           DISPLAY "INVOKE   " R " " G3.
           MOVE PB8257C :: "MA" (G4, G4) TO R.
           DISPLAY "INLINE   " R " " G4.
           MOVE "oneold" TO G5.
           MOVE PB8257F (TE (2), TE (2)) TO R.
           DISPLAY "SUBSCRIPT " R " " G5.
           STOP RUN.
       END PROGRAM PB8257A.
