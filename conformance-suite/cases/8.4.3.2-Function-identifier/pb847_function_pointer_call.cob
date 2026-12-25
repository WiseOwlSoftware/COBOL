*>--- conformance-case
*> id: pb847_function_pointer_call
*> rules: [SR-8.4.3.2.3-4, SR-8.4.3.2.3-5, GR-8.4.3.2.4-4,
*>    2014-GR-8.4.2.2.3-1, 2014-GR-8.4.2.2.3-4, 2014-GR-8.4.2.2.3-6,
*>    2014-GR-14.6.12.1.5-T14.33, 2014-SR-8.4.2.2.2-5,
*>    2014-SR-8.4.2.2.2-4, FMT-8.4.3.2.2, GR-8.4.3.2.4-6,
*>    GR-14.6.13.1.6-T13.47, 2014-FMT-8.4.2.2.1]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> ISO/IEC 1989:2023 §2023:8.4.3.2 — a function-identifier written with FUNCTION-POINTER-NAME-1, the consumer
      *> SET Format 8 (kb/Work PB452) landed without. kb/Work PB847.
      *>
      *> §2023:8.4.3.2.2 — the function-identifier's name is function-pointer-name-1, function-prototype-name-1 or
      *>   intrinsic-function-name-1; §2023:8.4.3.2.3 SR4 — "Function-pointer-name-1 shall be defined as a
      *>   function-pointer data item"; SR2 — with function-pointer-name-1 "the word FUNCTION may be omitted";
      *>   SR5 — "If function-pointer-name-1 is specified, the parentheses shall be specified."
      *> §2023:8.4.3.2.4 GR1 — the result's description is that of the RETURNING item "of the function prototype
      *>   identified by the TO phrase of the USAGE clause in the definition of function-pointer-name-1".
      *> §2023:8.4.3.2.4 GR4 — that prototype determines "the characteristics of the activated element", and GR6c —
      *>   "the runtime system attempts to execute the function at the address pointed to by
      *>   function-pointer-name-1. If function-pointer-name-1 is NULL, the EC-FUNCTION-PTR-NULL exception
      *>   condition is set to exist, no function is activated".
      *> §2023:14.9.39.4 GR14 — SET Format 8 stores a same-signature function's address; PBTRP has PBDBP's signature.
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   A=000000010  FP holds PBDBP's address; FUNCTION FP(5) activates it: 5 * 2.
      *>   B=000000015  FP re-SET to PBTRP (same signature, GR14); FP(5) — FUNCTION omitted (SR2) — activates
      *>                the function the pointer HOLDS (GR6c), not the prototype its TO phrase names: 5 * 3.
      *>   C=IF         FP(2) = 6 in an IF condition (the per-evaluation activation path): 2 * 3 = 6.
      *>   D=3          PERFORM VARYING IA FROM 1 UNTIL FP(IA) > 7 — the condition is evaluated before each pass
      *>                (§2023:14.9.28.4), activating PBTRP each time: 3, 6, 9 — so the loop stops with IA = 3 (moved to I).
      *>   Z=000000077  FUNCTION FZ() — a zero-argument function through a pointer; SR5's parentheses written.
      *>   H: EC-FUNCTION-PTR-NULL  FP is SET TO NULL; FP(5) raises GR6c's condition (checking is ON), and the
      *>                declarative associated with it runs (GR6f), reporting it through EXCEPTION-STATUS …
      *>   AFTER        … and RESUME AT NEXT STATEMENT continues after the statement that raised it (§2023:14.9.33.4
      *>                GR2 a) 2.).
*> Fails if another function than the one that the pointer holds is activated. (The three functions return one description; that the
*> prototype gives the result its description is in function_pointer_result_by_its_prototype.)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBDBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC S9(4).
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           COMPUTE L-RES = L-ARG * 2
           GOBACK.
       END FUNCTION PBDBP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBTRP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC S9(4).
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           COMPUTE L-RES = L-ARG * 3
           GOBACK.
       END FUNCTION PBTRP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBZRP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 77 TO L-RES
           GOBACK.
       END FUNCTION PBZRP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB847FP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBDBP
           FUNCTION PBTRP
           FUNCTION PBZRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO PBDBP.
       01 FZ USAGE FUNCTION-POINTER TO PBZRP.
       01 R PIC 9(9).
       01 I PIC 9.
      *> IA is passed BY REFERENCE (8.4.3.2.4 GR5 a - a receivable
      *> identifier) to the formal L-ARG PIC S9(4), and 8.4.3.2.3 SR13
      *> imports 14.8.2.3.2 rule 2: the two shall have the same PICTURE and
      *> SIGN clauses. The loop varied I PIC 9 itself until kb/Work PB1418
      *> made the function arm enforce the rule (COBOL2470); I still
      *> receives the final value, so the output is unchanged.
       01 IA PIC S9(4).
       01  R-E PIC ZZZZZZZZ9.
       01  I-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-NULL SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-PTR-NULL.
       D-NULL-P.
           DISPLAY "H: " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           >>TURN EC-FUNCTION-PTR-NULL CHECKING ON
           SET FP TO ADDRESS OF FUNCTION PBDBP
           COMPUTE R = FUNCTION FP(5)
           MOVE R TO R-E
           DISPLAY "A=" R-E
           SET FP TO ADDRESS OF FUNCTION PBTRP
           COMPUTE R = FP(5)
           MOVE R TO R-E
           DISPLAY "B=" R-E
           IF FP(2) = 6
               DISPLAY "C=IF"
           ELSE
               DISPLAY "C=ELSE"
           END-IF
           PERFORM VARYING IA FROM 1 BY 1 UNTIL FP(IA) > 7
               CONTINUE
           END-PERFORM
           MOVE IA TO I
           MOVE I TO I-E
           DISPLAY "D=" I-E
           SET FZ TO ADDRESS OF FUNCTION PBZRP
           COMPUTE R = FUNCTION FZ()
           MOVE R TO R-E
           DISPLAY "Z=" R-E
           SET FP TO NULL
           COMPUTE R = FP(5)
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM PB847FP.
