      *>--- conformance-case
      *> id: SR-8_4_3_12_3-2
      *> rules: [SR-8.4.3.12.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.12.3 SR2 (Function-address-identifier). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: "The VALUE clause shall not be specified if
      *> a USAGE clause with a phrase of FUNCTION-POINTER ... is also
      *> specified" (§2023:13.18.63.3 SR9), and the phrase is
      *> FUNCTION-POINTER TO function-prototype-name-1
      *> (§2023:13.18.60.2); the pointer starts null (§2023:13.18.63.4
      *> GR4).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(3).
       01 R PIC 9(3).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2.
       END FUNCTION DOUBLEIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLEIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO DOUBLEIT.
       01 W-IN PIC 9(3) VALUE 21.
       01 W-OUT PIC 9(3).
       01  W-OUT-E PIC ZZ9.
       PROCEDURE DIVISION.
           IF FP = NULL
               DISPLAY "NULL BEFORE"
           ELSE
               DISPLAY "NOT NULL BEFORE"
           END-IF.
           SET FP TO ADDRESS OF FUNCTION DOUBLEIT.
           IF FP NOT = NULL
               DISPLAY "SET AFTER"
           ELSE
               DISPLAY "NULL AFTER"
           END-IF.
           MOVE FUNCTION DOUBLEIT(W-IN) TO W-OUT.
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E.
           STOP RUN.
       END PROGRAM FADDRTST.
