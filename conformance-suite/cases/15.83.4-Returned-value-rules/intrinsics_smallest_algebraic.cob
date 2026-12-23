*>--- conformance-case
*> id: intrinsics_smallest_algebraic
*> rules: [RV-15.83.4-2, AR-15.83.3-1, FMT-15.83.2, RV-15.6-T21.77,
*>    RV-15.83.1-p1, RV-15.83.1-T1.2]
*> accept: {from: 2023}
*> requires: [A.3-16]
*> source-format: free
*>---
      *> ISO §2023:15.83 SMALLEST-ALGEBRAIC — the smallest positive value that may increment argument-1 (P11 Step 7
      *> golden; the function itself was already a compile-time PICTURE fold via BindAlgebraicFold). Values from
      *> the §2023:15.83.4 RVR2 NOTE table (docs/rearchitecture/PHASE-11-scout-notes.md spec:concat-smallest):
      *> S999 -> +1 (scale 0 => 10^0); 99V9(3) -> 0.001 (scale 3 => 10^-3); S9PP -> +100 (P-scaling, scale -2
      *> => 10^2); BINARY-CHAR UNSIGNED -> +1 (integer). NEW-IN-2023 (Annex E.3 item 29 "has been added").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11SMALLALG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-INT   PIC S999.
       01 X-FRAC  PIC 99V9(3).
       01 X-PSCL  PIC S9PP.
       01 X-BC    USAGE BINARY-CHAR UNSIGNED.
       01 R       PIC 999.999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION SMALLEST-ALGEBRAIC(X-INT) TO R
           DISPLAY "SA-INT=" R
           MOVE FUNCTION SMALLEST-ALGEBRAIC(X-FRAC) TO R
           DISPLAY "SA-FRAC=" R
           MOVE FUNCTION SMALLEST-ALGEBRAIC(X-PSCL) TO R
           DISPLAY "SA-PSCL=" R
           MOVE FUNCTION SMALLEST-ALGEBRAIC(X-BC) TO R
           DISPLAY "SA-BC=" R
           STOP RUN.
